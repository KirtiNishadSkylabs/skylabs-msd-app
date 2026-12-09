part of 'place_search_bloc.dart';

@immutable
sealed class PlaceSearchEvent {}

/// The text in the location field changed. Short text clears the list.
class OnSearchPlaces extends PlaceSearchEvent {
  final String query;

  OnSearchPlaces(this.query);
}
