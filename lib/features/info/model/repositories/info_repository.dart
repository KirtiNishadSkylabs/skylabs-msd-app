import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../info_models.dart';

abstract class InfoRepository {
  Future<Either<Failure, AboutUsModel>> getAboutUs();
  Future<Either<Failure, CareersModel>> getCareers();
  Future<Either<Failure, LegalPageModel>> getPrivacyPolicy();
  Future<Either<Failure, LegalPageModel>> getTermsOfService();
}
