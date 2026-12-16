import '../../../core/utils/json_utils.dart';

/// One line of a placed order.
class OrderItem {
  final String name;
  final bool isDeal;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  /// Id of the deal or product (matches the cart item's `ref.id`).
  final String? catalogId;
  final String? vendorName;
  final String? branchName;

  const OrderItem({
    required this.name,
    required this.isDeal,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.catalogId,
    this.vendorName,
    this.branchName,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    final unit = toDouble(json['unitPrice']) ?? 0;
    return OrderItem(
      name: (json['itemName'] ?? '') as String,
      isDeal: json['dealId'] != null || json['productId'] == null,
      quantity: quantity,
      unitPrice: unit,
      lineTotal: toDouble(json['lineTotal']) ?? unit * quantity,
      catalogId: (json['dealId'] ?? json['productId']) as String?,
      vendorName: json['vendorNameSnapshot'] as String?,
      branchName: json['branchNameSnapshot'] as String?,
    );
  }
}

/// A placed order: the `data` of `POST /orders/checkout`.
class PlacedOrder {
  final String id;
  final String status;
  final double total;
  final String? vendorName;
  final String contactName;
  final String contactPhone;
  final String contactEmail;
  final String shippingAddress;
  final String shippingCity;
  final String shippingState;
  final String shippingPincode;
  final List<OrderItem> items;
  final DateTime? createdAt;

  const PlacedOrder({
    required this.id,
    required this.status,
    required this.total,
    required this.items,
    this.createdAt,
    this.vendorName,
    this.contactName = '',
    this.contactPhone = '',
    this.contactEmail = '',
    this.shippingAddress = '',
    this.shippingCity = '',
    this.shippingState = '',
    this.shippingPincode = '',
  });

  /// "+91…, 2/16/2, Begum Gunj, Ayodhya, 224001" for the "Delivering to" row.
  String get deliveryText => [
    contactPhone.isEmpty ? null : contactPhone,
    shippingAddress,
    shippingCity,
    shippingPincode,
  ].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');

  /// The `data` of `GET /orders/me`: a list, or an object wrapping one under
  /// `items` / `orders` / `data`. Entries that are not orders are skipped.
  static List<PlacedOrder> listFromData(Object? data) {
    final list = switch (data) {
      List() => data,
      Map() => data['items'] ?? data['orders'] ?? data['data'],
      _ => null,
    };
    return [
      for (final o in (list is List ? list : const []))
        if (o is Map<String, dynamic>) PlacedOrder.fromJson(o),
    ];
  }

  factory PlacedOrder.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String?) ?? '';
    final vendor = json['vendor'];
    return PlacedOrder(
      id: json['id'] as String,
      status: text('status'),
      createdAt: DateTime.tryParse(text('createdAt'))?.toLocal(),
      total: toDouble(json['total']) ?? 0,
      vendorName:
          (vendor is Map ? vendor['businessName'] as String? : null) ??
          json['vendorNameSnapshot'] as String?,
      contactName: text('contactName'),
      contactPhone: text('contactPhone'),
      contactEmail: text('contactEmail'),
      shippingAddress: text('shippingAddress'),
      shippingCity: text('shippingCity'),
      shippingState: text('shippingState'),
      shippingPincode: text('shippingPincode'),
      items: [
        for (final i in (json['items'] as List? ?? const []))
          if (i is Map<String, dynamic>) OrderItem.fromJson(i),
      ],
    );
  }
}

/// What `POST /orders/me/{id}/pay` returns for an online payment: what the
/// Razorpay sheet needs. Field names vary, so the usual ones are accepted.
class PaymentIntent {
  final String? razorpayKey;
  final String? razorpayOrderId;

  /// In paise (Razorpay's unit), when the server sends it.
  final int? amountPaise;
  final String currency;

  const PaymentIntent({
    this.razorpayKey,
    this.razorpayOrderId,
    this.amountPaise,
    this.currency = 'INR',
  });

  /// True when there is enough to open Razorpay.
  bool get canOpenRazorpay => razorpayKey != null && razorpayOrderId != null;

  factory PaymentIntent.fromJson(Map<String, dynamic> json) {
    final nested = json['razorpay'] is Map<String, dynamic>
        ? json['razorpay'] as Map<String, dynamic>
        : const <String, dynamic>{};
    Object? pick(List<String> keys) {
      for (final source in [json, nested]) {
        for (final k in keys) {
          if (source[k] != null) return source[k];
        }
      }
      return null;
    }

    final amount = toDouble(pick(['amount']));
    return PaymentIntent(
      razorpayKey: pick([
        'keyId',
        'key',
        'razorpayKey',
        'razorpayKeyId',
      ])?.toString(),
      razorpayOrderId: pick([
        'razorpayOrderId',
        'gatewayOrderId',
        'providerOrderId',
      ])?.toString(),
      amountPaise: amount?.round(),
      currency: (pick(['currency']) ?? 'INR').toString(),
    );
  }
}
