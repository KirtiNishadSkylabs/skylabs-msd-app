import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/constants/app_configs.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exception_handler.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/local_storage.dart';
import '../user_location.dart';
import 'location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final Dio _ipDio;
  final LocalStorage _storage;

  /// [ipDio] is a plain client: the IP lookup is a third-party service, so it
  /// must not use [ApiBaseClient] (our backend's base URL and headers).
  LocationRepositoryImpl({Dio? ipDio, LocalStorage? storage})
    : _ipDio =
          ipDio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          ),
      _storage = storage ?? LocalStorage();

  @override
  Future<LocationAccess> checkAccess() async =>
      _toAccess(await Geolocator.checkPermission());

  @override
  Future<LocationAccess> requestAccess() async =>
      _toAccess(await Geolocator.requestPermission());

  LocationAccess _toAccess(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.always ||
        LocationPermission.whileInUse => LocationAccess.granted,
        LocationPermission.denied => LocationAccess.denied,
        LocationPermission.deniedForever ||
        LocationPermission.unableToDetermine => LocationAccess.blocked,
      };

  @override
  Future<Either<Failure, UserLocation>> getDeviceLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const Left(UnknownFailure(AppStrings.locationUnavailable));
      }
      // City-level accuracy is enough for filtering and is faster/cheaper.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final location = await _withAddress(position);
      await _save(location);
      return Right(location);
    } catch (_) {
      return const Left(UnknownFailure(AppStrings.locationUnavailable));
    }
  }

  /// Adds city/region/country by reverse geocoding; failure is not fatal.
  Future<UserLocation> _withAddress(Position position) async {
    String? city, region, country;
    try {
      final places = await Geocoding().placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (places.isNotEmpty) {
        final p = places.first;
        city = p.locality?.isNotEmpty == true
            ? p.locality
            : p.subAdministrativeArea;
        region = p.administrativeArea;
        country = p.country;
      }
    } catch (_) {}
    return UserLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      city: city,
      region: region,
      country: country,
      source: LocationSource.device,
    );
  }

  @override
  Future<Either<Failure, UserLocation>> getIpLocation() async {
    try {
      final response = await _ipDio.get(AppConfigs.ipLocationUrl);
      final json = response.data;
      if (json is Map<String, dynamic> && json['success'] != false) {
        final location = UserLocation.fromIpJson(json);
        await _save(location);
        return Right(location);
      }
      return const Left(UnknownFailure(AppStrings.locationUnavailable));
    } on DioException catch (e) {
      return Left(ExceptionHandler.handle(e));
    } catch (_) {
      return const Left(UnknownFailure(AppStrings.locationUnavailable));
    }
  }

  @override
  Future<Either<Failure, UserLocation>> searchPlace(String query) async {
    final result = await _lookupPlaces(query, limit: 1);
    return result.match((failure) async => Left(failure), (places) async {
      if (places.isEmpty) {
        return const Left(UnknownFailure(AppStrings.placeNotFound));
      }
      await _save(places.first);
      return Right(places.first);
    });
  }

  @override
  Future<Either<Failure, List<UserLocation>>> searchPlaces(String query) =>
      _lookupPlaces(query, limit: AppConfigs.placeSuggestionCount);

  /// Place lookup on OpenStreetMap Nominatim. This is the only method that
  /// knows the provider: swapping to Google Places later means changing it
  /// (and [UserLocation.fromNominatimJson]) only.
  Future<Either<Failure, List<UserLocation>>> _lookupPlaces(
    String query, {
    required int limit,
  }) async {
    try {
      final response = await _ipDio.get(
        AppConfigs.placeSearchUrl,
        queryParameters: {
          'q': query.trim(),
          'format': 'jsonv2',
          'addressdetails': 1,
          'limit': limit,
          'accept-language': 'en',
          'countrycodes': AppConfigs.placeSearchCountry.toLowerCase(),
        },
        // Nominatim's usage policy requires an identifying User-Agent.
        options: Options(headers: {'User-Agent': AppConfigs.placeSearchAgent}),
      );
      final json = response.data;
      final seen = <String>{};
      final places = [
        if (json is List)
          for (final r in json)
            ?UserLocation.tryFromNominatimJson(r as Map<String, dynamic>),
      ].where((p) => seen.add(p.label)).toList(); // drop same-label duplicates
      return Right(places);
    } on DioException catch (e) {
      return Left(ExceptionHandler.handle(e));
    } catch (e) {
      return const Left(UnknownFailure(AppStrings.placeNotFound));
    }
  }

  @override
  Future<UserLocation?> getSavedLocation() async => UserLocation.tryDecode(
    await _storage.getString(StorageKeys.userLocation),
  );

  @override
  Future<void> saveLocation(UserLocation location) => _save(location);

  Future<void> _save(UserLocation location) =>
      _storage.saveString(StorageKeys.userLocation, location.encode());
}
