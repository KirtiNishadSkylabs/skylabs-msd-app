class Endpoints {
  static const api = "/api/v1";

  static const auth = "$api/auth";
  static const otp = "$auth/otp/request";
  static const verifyOtp = "$auth/otp/verify";
  static const logout = "$auth/logout";

  static const catalog = "$api/catalog";
  static const categories = "$catalog/categories";
  static String categoryBySlug(String slug) =>
      "$categories/${Uri.encodeComponent(slug)}";
  static const deals = "$catalog/deals";
  static const products = "$catalog/products";
}
