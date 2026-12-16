class RoutesName {
  static const splashScreen = "/";
  static const introScreen = "/intro-screen";
  static const logInScreen = "/log-in-screen";
  static const otpScreen = "/otp-screen";
  static const homeScreen = "/home-screen";
  static const searchScreen = "/search-screen";
  static const paymentScreen = "/payment";
  static const checkoutScreen = "/checkout";
  static const cartScreen = "/cart";
  static const wishlistScreen = "/wishlist";
  static const accountScreen = "/account";
  static const profileScreen = "/account/profile";
  static const ordersScreen = "/account/orders";
  static const supportScreen = "/account/support";
  static const dealDetailScreen = "/deals/:slug";
  static const productDetailScreen = "/products/:slug";
  static String dealDetail(String slug) =>
      "/deals/${Uri.encodeComponent(slug)}";
  static String productDetail(String slug) =>
      "/products/${Uri.encodeComponent(slug)}";
  static const aboutUsScreen = "/about-us";
  static const careersScreen = "/careers";
  static const privacyScreen = "/privacy";
  static const termsScreen = "/terms";
  static const showcaseScreen = "/showcase-screen";
  static const cardsShowcaseScreen = "/cards-showcase-screen";
}
