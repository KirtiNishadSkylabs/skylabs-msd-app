import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../user_location.dart';

enum LocationAccess { granted, denied, blocked }

abstract class LocationRepository {
  Future<LocationAccess> checkAccess();

  Future<LocationAccess> requestAccess();

  Future<Either<Failure, UserLocation>> getDeviceLocation();

  Future<Either<Failure, UserLocation>> getIpLocation();

  Future<Either<Failure, UserLocation>> searchPlace(String query);

  Future<Either<Failure, List<UserLocation>>> searchPlaces(String query);

  Future<UserLocation?> getSavedLocation();

  /// Remembers [location] as the user's own choice.
  Future<void> saveLocation(UserLocation location);
}
