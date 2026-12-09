enum CatalogKind { deal, product }

/// Points at one deal or product for the cart and wishlist APIs.
class CatalogRef {
  final CatalogKind kind;
  final String id;

  /// Chosen deal package (deals only).
  final String? packageId;

  const CatalogRef.deal(this.id, {this.packageId}) : kind = CatalogKind.deal;

  const CatalogRef.product(this.id)
    : kind = CatalogKind.product,
      packageId = null;

  /// Same item (ignoring the chosen package) => same key.
  String get key => '${kind.name}:$id';

  /// Body of `POST /cart/items`.
  Map<String, dynamic> cartBody(int quantity) => switch (kind) {
    CatalogKind.deal => {
      'dealId': id,
      if (packageId != null) 'dealPackageId': packageId,
      'quantity': quantity,
    },
    CatalogKind.product => {'productId': id, 'quantity': quantity},
  };

  /// Body of `POST /wishlist`.
  Map<String, dynamic> get wishlistBody => switch (kind) {
    CatalogKind.deal => {'dealId': id},
    CatalogKind.product => {'productId': id},
  };
}
