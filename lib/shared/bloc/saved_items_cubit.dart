import 'package:bloc/bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../core/error/failure.dart';
import '../models/saved_item.dart';

sealed class SavedItemsState {
  const SavedItemsState();
}

class SavedItemsLoading extends SavedItemsState {
  const SavedItemsLoading();
}

class SavedItemsLoaded extends SavedItemsState {
  final List<SavedItem> items;
  const SavedItemsLoaded(this.items);
}

class SavedItemsError extends SavedItemsState {
  final String message;
  const SavedItemsError(this.message);
}

/// Loads the cart or wishlist rows through [fetch].
class SavedItemsCubit extends Cubit<SavedItemsState> {
  final Future<Either<Failure, List<SavedItem>>> Function() fetch;

  SavedItemsCubit({required this.fetch}) : super(const SavedItemsLoading()) {
    load();
  }

  /// Shows [items] without refetching (after a local change such as a removal).
  void replace(List<SavedItem> items) => emit(SavedItemsLoaded(items));

  Future<void> load() async {
    emit(const SavedItemsLoading());
    final result = await fetch();
    if (isClosed) return;
    emit(
      result.match(
        (failure) => SavedItemsError(failure.message),
        (items) => SavedItemsLoaded(items),
      ),
    );
  }
}
