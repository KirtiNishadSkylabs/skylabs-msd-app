import 'package:bloc/bloc.dart';

import '../../core/services/session_service.dart';
import '../../features/cart/model/repositories/cart_repository.dart';
import '../../features/wishlist/model/repositories/wishlist_repository.dart';

/// How many items are in the cart and the wishlist (for the nav bar badges).
class NavCounts {
  final int cart;
  final int wishlist;

  const NavCounts({this.cart = 0, this.wishlist = 0});

  @override
  bool operator ==(Object other) =>
      other is NavCounts && other.cart == cart && other.wishlist == wishlist;

  @override
  int get hashCode => Object.hash(cart, wishlist);
}

/// App-wide. Call [refresh] whenever the cart or wishlist may have changed;
/// signed out or offline simply leaves the counts at what they were / zero.
class NavCountsCubit extends Cubit<NavCounts> {
  final CartRepository cartRepository;
  final WishlistRepository wishlistRepository;
  final Future<bool> Function() _isLoggedIn;

  NavCountsCubit({
    required this.cartRepository,
    required this.wishlistRepository,
    Future<bool> Function()? isLoggedIn,
  }) : _isLoggedIn = isLoggedIn ?? (() => SessionService().isLoggedIn()),
       super(const NavCounts());

  Future<void> refresh() async {
    if (!await _isLoggedIn()) {
      if (!isClosed) emit(const NavCounts());
      return;
    }
    final results = await Future.wait([
      cartRepository.getItems(),
      wishlistRepository.getItems(),
    ]);
    if (isClosed) return;
    emit(
      NavCounts(
        cart: results[0].match((_) => state.cart, (items) => items.length),
        wishlist: results[1].match(
          (_) => state.wishlist,
          (items) => items.length,
        ),
      ),
    );
  }
}
