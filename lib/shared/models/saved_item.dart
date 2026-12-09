import '../../core/utils/json_utils.dart';
import 'catalog_ref.dart';

/// One row of the cart or wishlist: a deal or product plus what to show for it.
class SavedItem {
  final CatalogRef ref;
  final String title;
  final String? slug;
  final String? image;
  final double? price;
  final double? originalPrice;
  final int? discountPercent;
  final String? vendorName;

  /// e.g. "Lajpat Nagar, New Delhi".
  final String? locationText;
  final int quantity;

  /// Id of the cart / wishlist row itself (used to update or remove it).
  final String? itemId;

  /// Branch the item is sold at, e.g. "Saket Branch".
  final String? branchName;
  final int? durationMinutes;

  const SavedItem({
    required this.ref,
    required this.title,
    this.slug,
    this.image,
    this.price,
    this.originalPrice,
    this.discountPercent,
    this.vendorName,
    this.locationText,
    this.quantity = 1,
    this.itemId,
    this.branchName,
    this.durationMinutes,
  });

  /// Reads `data` of `GET /cart` or `GET /wishlist`: a list, or an object that
  /// holds one under `items`. Rows that cannot be understood are skipped.
  static List<SavedItem> listFrom(Object? data) {
    final list = data is List
        ? data
        : (data is Map ? (data['items'] ?? data['wishlist']) : null);
    if (list is! List) return const [];
    return [
      for (final row in list)
        if (row is Map<String, dynamic>) ?_tryFrom(row),
    ];
  }

  /// A row is either flat, or wraps the item under `deal` / `product`.
  static SavedItem? _tryFrom(Map<String, dynamic> row) {
    final deal = row['deal'];
    final product = row['product'];
    final isDeal = deal is Map<String, dynamic>;
    final isProduct = product is Map<String, dynamic>;
    final Map<String, dynamic> item = isDeal
        ? deal
        : isProduct
        ? product
        : row;
    final id =
        (isDeal || isProduct ? item['id'] : null) ??
        row['dealId'] ??
        row['productId'] ??
        item['id'];
    if (id is! String) return null;
    final asProduct =
        isProduct || row['productId'] != null || row['type'] == 'PRODUCT';

    final images = item['images'];
    final image =
        item['image'] ??
        item['thumbnail'] ??
        (images is List && images.isNotEmpty ? images.first : null);
    final vendor = item['vendor'];
    final branch = item['branch'];
    final vendorCity = vendor is Map ? vendor['city'] as String? : null;

    return SavedItem(
      ref: asProduct ? CatalogRef.product(id) : CatalogRef.deal(id),
      title: (item['title'] ?? item['name'] ?? '') as String,
      slug: item['slug'] as String?,
      image: image?.toString(),
      price: toDouble(item['salePrice'] ?? item['price'] ?? row['price']),
      originalPrice: toDouble(item['originalPrice']),
      discountPercent: ((item['discountPercent'] ?? item['discount']) as num?)
          ?.toInt(),
      vendorName:
          (vendor is Map ? vendor['businessName'] as String? : null) ??
          item['brand'] as String?,
      locationText:
          (branch is Map
              ? (branch['address'] ?? branch['city']) as String?
              : null) ??
          vendorCity,
      quantity: (row['quantity'] as num?)?.toInt() ?? 1,
      itemId: row['id'] as String?,
      branchName: branch is Map ? branch['name'] as String? : null,
      durationMinutes: (item['durationMinutes'] as num?)?.toInt(),
    );
  }
}
