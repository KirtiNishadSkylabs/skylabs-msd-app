part of 'home_sections_bloc.dart';

@immutable
sealed class HomeSectionsEvent {}

/// Loads the tagged sections, for the user's [state] when known.
class OnLoadHomeSections extends HomeSectionsEvent {
  final String? state;

  OnLoadHomeSections({this.state});
}
