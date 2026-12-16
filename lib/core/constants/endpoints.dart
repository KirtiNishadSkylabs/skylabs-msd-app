class Endpoints {
  static const api = "/api/v1";

  static const auth = "$api/auth";
  static const otp = "$auth/otp/request";
  static const verifyOtp = "$auth/otp/verify";
  static const logout = "$auth/logout";
  static const csrf = "$auth/csrf";
  static const refresh = "$auth/refresh";

  // Signed-in only: the current user (name, phone, email, address).
  static const me = "$api/rbac/users/me";
  static const dashboardSummary = "$api/customer/dashboard-summary";
  static const support = "$api/customer/support";
  static const myOrders = "$api/orders/me";

  static const checkoutOrder = "$api/orders/checkout";
  static String payOrder(String orderId) =>
      "$api/orders/me/${Uri.encodeComponent(orderId)}/pay";

  static const catalog = "$api/catalog";
  static const categories = "$catalog/categories";
  static String categoryBySlug(String slug) =>
      "$categories/${Uri.encodeComponent(slug)}";
  static const homeHero = "$catalog/home-hero";
  static const homeTagSections = "$catalog/home-tag-sections";
  static const deals = "$catalog/deals";
  static String dealBySlug(String slug) =>
      "$deals/${Uri.encodeComponent(slug)}";
  static const products = "$catalog/products";
  static String productBySlug(String slug) =>
      "$products/${Uri.encodeComponent(slug)}";

  static const aboutUs = "$catalog/about-us";
  static const careers = "$catalog/careers";
  static const pages = "$catalog/pages";
  static const privacyPage = "$pages/privacy";
  static const termsPage = "$pages/terms";

  // Signed-in only: these need the access token.
  static const cart = "$api/cart";
  static const cartItems = "$cart/items";
  static String cartItem(String itemId) => "$cartItems/$itemId";
  static const wishlist = "$api/wishlist";
  static String wishlistDeal(String dealId) => "$wishlist/$dealId";
  static String wishlistProduct(String productId) =>
      "$wishlist/product/$productId";
  static String wishlistCheckDeal(String dealId) => "$wishlist/check/$dealId";
  static String wishlistCheckProduct(String productId) =>
      "$wishlist/check/product/$productId";
}
