import 'package:go_router/go_router.dart';
import 'package:msd/core/routing/routes_name.dart';
import 'package:msd/features/auth/screen/auth_screen.dart';

import '../../features/home/screens/home_screen.dart';
import '../../cards_showcase.dart';
import '../../m3_showcase.dart';
import '../../features/intro/intro_screen.dart';
import '../../features/auth/screen/otp_screen.dart';
import '../../features/search/screen/search_screen.dart';
import '../../features/detail/screens/catalog_detail_screens.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/checkout/screens/checkout_screen.dart';
import '../../features/checkout/screens/payment_screen.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/wishlist/screens/wishlist_screen.dart';
import '../../features/account/screens/account_tab.dart';
import '../../features/account/screens/orders_screen.dart';
import '../../features/account/screens/profile_screen.dart';
import '../../features/account/screens/support_screen.dart';
import '../../features/info/screens/about_us_screen.dart';
import '../../features/info/screens/careers_screen.dart';
import '../../features/info/screens/legal_page_screen.dart';

class AppRoutes {
  static const initial = RoutesName.splashScreen;
  // static const initial = RoutesName.homeScreen;

  static final routes = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: RoutesName.splashScreen,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutesName.introScreen,
        builder: (_, _) => const IntroScreen(),
      ),
      GoRoute(
        path: RoutesName.logInScreen,
        builder: (_, _) => const AuthScreen(),
      ),
      GoRoute(
        path: RoutesName.otpScreen,
        builder: (_, state) {
          final args = state.extra as OtpScreenArgs;
          return OtpScreen(
            destination: args.destination,
            isPhone: args.isPhone,
          );
        },
      ),
      GoRoute(
        path: RoutesName.homeScreen,
        builder: (_, _) => const HomeScreen(),
      ),
      GoRoute(
        path: RoutesName.searchScreen,
        builder: (_, state) =>
            SearchScreen(category: state.extra as SearchCategoryArgs?),
      ),
      GoRoute(
        path: RoutesName.checkoutScreen,
        builder: (_, state) => CheckoutScreen(
          lines: (state.extra as CheckoutArgs?)?.lines ?? const [],
        ),
      ),
      GoRoute(
        path: RoutesName.paymentScreen,
        redirect: (_, state) =>
            state.extra is PaymentArgs ? null : RoutesName.homeScreen,
        builder: (_, state) {
          final args = state.extra as PaymentArgs;
          return PaymentScreen(order: args.order, lines: args.lines);
        },
      ),
      GoRoute(
        path: RoutesName.cartScreen,
        builder: (_, _) => const CartScreen(),
      ),
      GoRoute(
        path: RoutesName.wishlistScreen,
        builder: (_, _) => const WishlistScreen(),
      ),
      GoRoute(
        path: RoutesName.accountScreen,
        builder: (_, _) => const AccountScreen(),
      ),
      GoRoute(
        path: RoutesName.profileScreen,
        builder: (_, _) => const ProfileScreen(),
      ),
      GoRoute(
        path: RoutesName.ordersScreen,
        builder: (_, _) => const OrdersScreen(),
      ),
      GoRoute(
        path: RoutesName.supportScreen,
        builder: (_, _) => const SupportScreen(),
      ),
      GoRoute(
        path: RoutesName.dealDetailScreen,
        builder: (_, state) =>
            DealDetailScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: RoutesName.productDetailScreen,
        builder: (_, state) =>
            ProductDetailScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: RoutesName.aboutUsScreen,
        builder: (_, _) => const AboutUsScreen(),
      ),
      GoRoute(
        path: RoutesName.careersScreen,
        builder: (_, _) => const CareersScreen(),
      ),
      GoRoute(
        path: RoutesName.privacyScreen,
        builder: (_, _) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: RoutesName.termsScreen,
        builder: (_, _) => const TermsScreen(),
      ),
      GoRoute(
        path: RoutesName.showcaseScreen,
        builder: (_, _) => const M3ShowcasePage(),
      ),
      GoRoute(
        path: RoutesName.cardsShowcaseScreen,
        builder: (_, _) => const CardsShowcasePage(),
      ),
    ],
  );
}
