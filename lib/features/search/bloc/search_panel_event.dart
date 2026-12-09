part of 'search_panel_bloc.dart';

@immutable
sealed class SearchPanelEvent {}

/// The text (or the chosen location) changed. Fewer than 2 characters clears
/// the panel. [debounce] is false when re-running for a new location.
class OnPanelQueryChanged extends SearchPanelEvent {
  final String query;
  final double? latitude;
  final double? longitude;
  final SearchFilters filters;
  final bool debounce;

  OnPanelQueryChanged({
    required this.query,
    this.latitude,
    this.longitude,
    this.filters = const SearchFilters(),
    this.debounce = true,
  });
}

class OnPanelReset extends SearchPanelEvent {}
