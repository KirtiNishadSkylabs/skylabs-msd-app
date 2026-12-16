import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../checkout_details.dart';
import '../order.dart';

/// How the customer pays.
enum PaymentMethod { online, cashOnDelivery }

abstract class CheckoutRepository {
  /// `GET /rbac/users/me`: the signed-in user's saved details.
  Future<Either<Failure, CheckoutDetails>> getMyDetails();

  /// `POST /orders/checkout`: turns the cart into an order for [details].
  Future<Either<Failure, PlacedOrder>> createOrder(CheckoutDetails details);

  /// `POST /orders/me/{orderId}/pay` (no body): creates the Razorpay order
  /// and returns what the Razorpay sheet needs.
  Future<Either<Failure, PaymentIntent>> pay(String orderId);
}
