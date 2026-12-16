import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:meta/meta.dart';

import '../model/home_tag_section.dart';
import '../model/repositories/home_repository.dart';

part 'home_sections_event.dart';

part 'home_sections_state.dart';

class HomeSectionsBloc extends Bloc<HomeSectionsEvent, HomeSectionsState> {
  final HomeRepository homeRepository;

  HomeSectionsBloc({required this.homeRepository})
    : super(HomeSectionsInitial()) {
    on<OnLoadHomeSections>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    OnLoadHomeSections event,
    Emitter<HomeSectionsState> emit,
  ) async {
    if (state is! HomeSectionsLoaded) emit(HomeSectionsLoading());

    final result = await homeRepository.getHomeTagSections(state: event.state);
    result.match(
      (failure) => emit(HomeSectionsError(failure.message)),
      (sections) => emit(HomeSectionsLoaded(sections)),
    );
  }
}
