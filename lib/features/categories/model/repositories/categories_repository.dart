import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../category_model.dart';

abstract class CategoriesRepository {
  Future<Either<Failure, List<CategoryModel>>> getCategories();

  /// One category with its active sub-categories, by the `slug` the category
  /// list returned.
  Future<Either<Failure, CategoryModel>> getCategory(String slug);
}
