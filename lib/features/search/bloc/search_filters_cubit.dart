import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/search_filters.dart';

/// The filters chosen on the search screen. Screen-local like the picked
/// location: every visit starts from [SearchFilters.initial], or from
/// [start] when the screen is opened for a category.
class SearchFiltersCubit extends Cubit<SearchFilters> {
  SearchFiltersCubit([SearchFilters? start])
    : super(start ?? SearchFilters.initial);

  void apply(SearchFilters filters) => emit(filters);

  void reset() => emit(SearchFilters.initial);
}
