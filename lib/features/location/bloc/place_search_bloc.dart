import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:meta/meta.dart';

import '../../../core/constants/app_configs.dart';
import '../model/repositories/location_repository.dart';
import '../model/user_location.dart';

part 'place_search_event.dart';

part 'place_search_state.dart';

/// Suggests places while the user types in the location picker.
class PlaceSearchBloc extends Bloc<PlaceSearchEvent, PlaceSearchState> {
  final LocationRepository locationRepository;
  final Duration debounce;

  PlaceSearchBloc({
    required this.locationRepository,
    this.debounce = const Duration(milliseconds: 600),
  }) : super(PlaceSearchInitial()) {
    // restartable: a newer keystroke cancels the older (debouncing) request.
    on<OnSearchPlaces>(_onSearch, transformer: restartable());
  }

  Future<void> _onSearch(
    OnSearchPlaces event,
    Emitter<PlaceSearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.length < AppConfigs.searchMinChars) {
      emit(PlaceSearchInitial());
      return;
    }

    await Future<void>.delayed(debounce);
    emit(PlaceSearchLoading());

    final result = await locationRepository.searchPlaces(query);
    result.match(
      (failure) => emit(PlaceSearchError(failure.message)),
      (places) => emit(PlaceSearchLoaded(query: query, places: places)),
    );
  }
}
