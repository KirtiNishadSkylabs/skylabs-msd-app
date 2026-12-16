import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../home_hero_slide.dart';
import '../home_tag_section.dart';

abstract class HomeRepository {
  /// The slides of the home hero slider (deals and products). [state] limits
  /// them to that state; null returns them for every state.
  Future<Either<Failure, List<HomeHeroSlide>>> getHomeHero({String? state});

  /// The tagged deal sections of the home screen. [state] (e.g. "Karnataka")
  /// limits the deals to that state; null returns them for every state.
  Future<Either<Failure, List<HomeTagSection>>> getHomeTagSections({
    String? state,
  });
}
