part of 'place_search_bloc.dart';

@immutable
sealed class PlaceSearchState {}

final class PlaceSearchInitial extends PlaceSearchState {}

final class PlaceSearchLoading extends PlaceSearchState {}

final class PlaceSearchLoaded extends PlaceSearchState {
  final String query;
  final List<UserLocation> places;

  PlaceSearchLoaded({required this.query, required this.places});
}

final class PlaceSearchError extends PlaceSearchState {
  final String message;

  PlaceSearchError(this.message);
}
