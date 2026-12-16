part of 'home_hero_bloc.dart';

@immutable
sealed class HomeHeroState {}

final class HomeHeroInitial extends HomeHeroState {}

final class HomeHeroLoading extends HomeHeroState {}

final class HomeHeroLoaded extends HomeHeroState {
  final List<HomeHeroSlide> slides;

  HomeHeroLoaded(this.slides);
}

final class HomeHeroError extends HomeHeroState {
  final String message;

  HomeHeroError(this.message);
}
