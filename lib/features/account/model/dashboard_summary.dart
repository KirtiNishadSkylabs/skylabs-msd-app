/// `data` of `GET /customer/dashboard-summary`.
class DashboardSummary {
  final int dealCount;
  final int productsBoughtCount;
  final int cartItemCount;
  final int wishlistItemCount;

  const DashboardSummary({
    this.dealCount = 0,
    this.productsBoughtCount = 0,
    this.cartItemCount = 0,
    this.wishlistItemCount = 0,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    int count(String key) => (json[key] as num?)?.toInt() ?? 0;
    return DashboardSummary(
      dealCount: count('totalDealCount'),
      productsBoughtCount: count('totalProductBoughtCount'),
      cartItemCount: count('cartItemCount'),
      wishlistItemCount: count('wishlistItemCount'),
    );
  }
}
