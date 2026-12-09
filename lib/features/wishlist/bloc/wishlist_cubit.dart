import 'package:bloc/bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/services/session_service.dart';
import '../../../shared/models/action_outcome.dart';
import '../../../shared/models/catalog_ref.dart';
import '../model/repositories/wishlist_repository.dart';

/// [saved] / [busy] hold [CatalogRef.key]s.
class WishlistState {
  final Set<String> saved;
  final Set<String> busy;

  const WishlistState({this.saved = const {}, this.busy = const {}});

  bool isSaved(CatalogRef ref) => saved.contains(ref.key);
}

class WishlistCubit extends Cubit<WishlistState> {
  final WishlistRepository wishlistRepository;
  final Future<bool> Function() _isLoggedIn;

  WishlistCubit({
    required this.wishlistRepository,
    Future<bool> Function()? isLoggedIn,
  }) : _isLoggedIn = isLoggedIn ?? (() => SessionService().isLoggedIn()),
       super(const WishlistState());

  /// Finds out whether [ref] is already saved (so the heart is right when a
  /// detail page opens). Silent: signed out or offline just leaves it empty.
  Future<void> load(CatalogRef ref) async {
    if (!await _isLoggedIn()) return;
    final result = await wishlistRepository.isWishlisted(ref);
    if (isClosed) return;
    result.match((_) {}, (saved) => _set(ref, saved));
  }

  Future<ActionOutcome> toggle(CatalogRef ref) async {
    if (state.busy.contains(ref.key)) {
      return const ActionOutcome.failed(AppStrings.pleaseWait);
    }
    if (!await _isLoggedIn()) {
      return const ActionOutcome.signInRequired(AppStrings.signInRequired);
    }

    final wasSaved = state.isSaved(ref);
    emit(WishlistState(saved: state.saved, busy: {...state.busy, ref.key}));
    final result = wasSaved
        ? await wishlistRepository.remove(ref)
        : await wishlistRepository.add(ref);
    if (isClosed) return const ActionOutcome.ok('');

    final busy = {...state.busy}..remove(ref.key);
    return result.match(
      (failure) {
        emit(WishlistState(saved: state.saved, busy: busy));
        return ActionOutcome.failed(failure.message);
      },
      (_) {
        final saved = {...state.saved};
        wasSaved ? saved.remove(ref.key) : saved.add(ref.key);
        emit(WishlistState(saved: saved, busy: busy));
        return ActionOutcome.ok(
          wasSaved
              ? AppStrings.removedFromWishlist
              : AppStrings.addedToWishlist,
        );
      },
    );
  }

  void _set(CatalogRef ref, bool saved) {
    final next = {...state.saved};
    saved ? next.add(ref.key) : next.remove(ref.key);
    emit(WishlistState(saved: next, busy: state.busy));
  }
}
