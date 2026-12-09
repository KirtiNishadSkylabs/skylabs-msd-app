part of 'location_bloc.dart';

@immutable
sealed class LocationState {}

final class LocationInitial extends LocationState {}

final class LocationLoading extends LocationState {}

/// The UI should ask the user (dialog) before the system permission prompt.
final class LocationPermissionNeeded extends LocationState {}

final class LocationLoaded extends LocationState {
  final UserLocation location;

  LocationLoaded(this.location);
}

/// Changing the location failed (e.g. place not found). Emitted only to notify
/// the UI; the previous [LocationLoaded] state is restored right after.
final class LocationChangeFailed extends LocationState {
  final String message;

  LocationChangeFailed(this.message);
}

final class LocationError extends LocationState {
  final String message;

  LocationError(this.message);
}
