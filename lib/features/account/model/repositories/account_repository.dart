import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../checkout/model/order.dart';
import '../account_profile.dart';
import '../dashboard_summary.dart';

abstract class AccountRepository {
  /// `GET /rbac/users/me`.
  Future<Either<Failure, AccountProfile>> getProfile();

  /// `GET /customer/dashboard-summary`.
  Future<Either<Failure, DashboardSummary>> getDashboardSummary();

  /// `GET /orders/me?pageSize=50`: the caller's orders, newest first.
  Future<Either<Failure, List<PlacedOrder>>> getOrders();

  /// `POST /customer/support`.
  Future<Either<Failure, Unit>> sendSupportRequest({
    required String subject,
    required String message,
  });
}
