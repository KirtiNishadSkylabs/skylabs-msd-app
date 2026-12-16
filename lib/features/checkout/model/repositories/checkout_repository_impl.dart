import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/endpoints.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/api_base_client.dart';
import '../../../../core/services/api_call.dart';
import '../checkout_details.dart';
import '../order.dart';
import 'checkout_repository.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  final Dio _dio;

  CheckoutRepositoryImpl({Dio? dio}) : _dio = dio ?? ApiBaseClient().client;

  @override
  Future<Either<Failure, CheckoutDetails>> getMyDetails() => safeApiCall(
    () => _dio.get(Endpoints.me),
    (body) => CheckoutDetails.fromJson(body['data'] as Map<String, dynamic>),
  );

  @override
  Future<Either<Failure, PlacedOrder>> createOrder(CheckoutDetails details) =>
      safeApiCall(
        () => _dio.post(
          Endpoints.checkoutOrder,
          // Same field names as the order that comes back.
          data: {
            'contactName': details.fullName,
            'contactPhone': details.mobile,
            'contactEmail': details.email,
            'shippingAddress': details.address,
            'shippingCity': details.city,
            'shippingState': details.state,
            'shippingPincode': details.pincode,
          },
        ),
        (body) => PlacedOrder.fromJson(body['data'] as Map<String, dynamic>),
      );

  @override
  Future<Either<Failure, PaymentIntent>> pay(String orderId) => safeApiCall(
    () => _dio.post(Endpoints.payOrder(orderId)),
    (body) => PaymentIntent.fromJson(body['data'] as Map<String, dynamic>),
  );
}
