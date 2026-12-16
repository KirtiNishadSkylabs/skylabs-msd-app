import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:meta/meta.dart';

import '../model/home_hero_slide.dart';
import '../model/repositories/home_repository.dart';

part 'home_hero_event.dart';

part 'home_hero_state.dart';

class HomeHeroBloc extends Bloc<HomeHeroEvent, HomeHeroState> {
  final HomeRepository homeRepository;

  HomeHeroBloc({required this.homeRepository}) : super(HomeHeroInitial()) {
    on<OnLoadHomeHero>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    OnLoadHomeHero event,
    Emitter<HomeHeroState> emit,
  ) async {
    if (state is! HomeHeroLoaded) emit(HomeHeroLoading());

    final result = await homeRepository.getHomeHero(state: event.state);
    result.match(
      (failure) => emit(HomeHeroError(failure.message)),
      (slides) => emit(HomeHeroLoaded(slides)),
    );
  }
}
