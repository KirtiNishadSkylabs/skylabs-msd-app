import 'package:bloc/bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';

sealed class DetailState<T> {
  const DetailState();
}

class DetailLoading<T> extends DetailState<T> {
  const DetailLoading();
}

class DetailError<T> extends DetailState<T> {
  final String message;

  const DetailError(this.message);
}

class DetailLoaded<T> extends DetailState<T> {
  final T item;

  const DetailLoaded(this.item);
}

/// Loads one item (a deal or a product) by slug when its page opens.
class DetailCubit<T> extends Cubit<DetailState<T>> {
  final Future<Either<Failure, T>> Function() _load;

  DetailCubit(this._load) : super(const DetailLoading()) {
    load();
  }

  Future<void> load() async {
    emit(const DetailLoading());
    final result = await _load();
    if (isClosed) return;
    result.match(
      (failure) => emit(DetailError(failure.message)),
      (item) => emit(DetailLoaded(item)),
    );
  }
}
