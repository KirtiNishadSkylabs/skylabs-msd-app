part of 'home_hero_bloc.dart';

@immutable
sealed class HomeHeroEvent {}

/// Loads the hero slides, for the user's [state] when known.
class OnLoadHomeHero extends HomeHeroEvent {
  final String? state;

  OnLoadHomeHero({this.state});
}
