part of 'location_bloc.dart';

@immutable
sealed class LocationEvent {}

/// Starts (or refreshes) location detection.
///
/// A location the user picked by hand is kept, unless [forceDetect] is true
/// ("Use current location").
class OnFetchLocation extends LocationEvent {
  final bool forceDetect;

  OnFetchLocation({this.forceDetect = false});
}

/// The user typed a place (e.g. "Noida") to use instead of the detected one.
class OnChangeLocation extends LocationEvent {
  final String query;

  OnChangeLocation({required this.query});
}

/// The user picked a place from the suggestions; it becomes the location.
class OnSelectLocation extends LocationEvent {
  final UserLocation location;

  OnSelectLocation(this.location);
}

/// The user's answer to the in-app "Allow location access?" dialog.
class OnLocationPermissionAnswered extends LocationEvent {
  final bool allow;

  OnLocationPermissionAnswered({required this.allow});
}
