import 'package:bloc/bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/services/session_service.dart';
import '../../../shared/models/action_outcome.dart';
import '../../../shared/models/catalog_ref.dart';
import '../model/repositories/cart_repository.dart';

/// Keys ([CatalogRef.key]) of the items currently being added.
class CartState {
  final Set<String> adding;

  const CartState({this.adding = const {}});
}

class CartCubit extends Cubit<CartState> {
  final CartRepository cartRepository;
  final Future<bool> Function() _isLoggedIn;

  CartCubit({required this.cartRepository, Future<bool> Function()? isLoggedIn})
    : _isLoggedIn = isLoggedIn ?? (() => SessionService().isLoggedIn()),
      super(const CartState());

  Future<ActionOutcome> add(CatalogRef ref, {int quantity = 1}) async {
    if (state.adding.contains(ref.key)) {
      return const ActionOutcome.failed(AppStrings.addingToCart);
    }
    if (!await _isLoggedIn()) {
      return const ActionOutcome.signInRequired(AppStrings.signInRequired);
    }

    emit(CartState(adding: {...state.adding, ref.key}));
    final result = await cartRepository.addItem(ref, quantity: quantity);
    if (!isClosed) {
      emit(CartState(adding: {...state.adding}..remove(ref.key)));
    }
    return result.match(
      (failure) => ActionOutcome.failed(failure.message),
      (_) => const ActionOutcome.ok(AppStrings.addedToCart),
    );
  }
}
