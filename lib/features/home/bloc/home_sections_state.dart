part of 'home_sections_bloc.dart';

@immutable
sealed class HomeSectionsState {}

final class HomeSectionsInitial extends HomeSectionsState {}

final class HomeSectionsLoading extends HomeSectionsState {}

final class HomeSectionsLoaded extends HomeSectionsState {
  final List<HomeTagSection> sections;

  HomeSectionsLoaded(this.sections);
}

final class HomeSectionsError extends HomeSectionsState {
  final String message;

  HomeSectionsError(this.message);
}
