import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../core/constants/app_strings.dart';
import '../model/repositories/location_repository.dart';
import '../model/user_location.dart';

part 'location_event.dart';

part 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository locationRepository;

  LocationBloc({required this.locationRepository}) : super(LocationInitial()) {
    on<OnFetchLocation>(_onFetch);
    on<OnLocationPermissionAnswered>(_onPermissionAnswered);
    on<OnChangeLocation>(_onChange);
    on<OnSelectLocation>(_onSelect);
  }

  Future<void> _onSelect(
    OnSelectLocation event,
    Emitter<LocationState> emit,
  ) async {
    await locationRepository.saveLocation(event.location);
    emit(LocationLoaded(event.location));
  }

  Future<void> _onChange(
    OnChangeLocation event,
    Emitter<LocationState> emit,
  ) async {
    final previous = state is LocationLoaded ? state : null;
    emit(LocationLoading());

    final result = await locationRepository.searchPlace(event.query);
    await result.match((failure) async {
      emit(LocationChangeFailed(failure.message));
      // Keep showing the location we had before the failed attempt.
      emit(previous ?? LocationError(failure.message));
    }, (location) async => emit(LocationLoaded(location)));
  }

  Future<void> _onFetch(
    OnFetchLocation event,
    Emitter<LocationState> emit,
  ) async {
    if (!event.forceDetect) {
      final saved = await locationRepository.getSavedLocation();
      if (saved?.source == LocationSource.manual) {
        emit(LocationLoaded(saved!)); // the user's own choice wins
        return;
      }
    }

    emit(LocationLoading());

    switch (await locationRepository.checkAccess()) {
      case LocationAccess.granted:
        await _fromDevice(emit);
      case LocationAccess.denied:
        // Let the UI explain first, then show the system dialog.
        emit(LocationPermissionNeeded());
      case LocationAccess.blocked:
        await _fromIp(emit);
    }
  }

  Future<void> _onPermissionAnswered(
    OnLocationPermissionAnswered event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationLoading());

    if (!event.allow) return _fromIp(emit);

    final access = await locationRepository.requestAccess();
    if (access == LocationAccess.granted) {
      await _fromDevice(emit);
    } else {
      await _fromIp(emit); // user denied the system dialog
    }
  }

  Future<void> _fromDevice(Emitter<LocationState> emit) async {
    final result = await locationRepository.getDeviceLocation();
    await result.match(
      (_) => _fromIp(emit), // GPS off / timed out -> fall back to IP
      (location) async => emit(LocationLoaded(location)),
    );
  }

  Future<void> _fromIp(Emitter<LocationState> emit) async {
    final result = await locationRepository.getIpLocation();
    await result.match((failure) async {
      // Offline etc.: reuse the last known location if we have one.
      final saved = await locationRepository.getSavedLocation();
      emit(
        saved != null
            ? LocationLoaded(saved)
            : LocationError(
                failure.message.isEmpty
                    ? AppStrings.locationUnavailable
                    : failure.message,
              ),
      );
    }, (location) async => emit(LocationLoaded(location)));
  }
}
