import 'package:bloc/bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';

sealed class InfoState<T> {
  const InfoState();
}

final class InfoLoading<T> extends InfoState<T> {
  const InfoLoading();
}

final class InfoLoaded<T> extends InfoState<T> {
  final T data;
  const InfoLoaded(this.data);
}

final class InfoError<T> extends InfoState<T> {
  final String message;
  const InfoError(this.message);
}

/// Loads one read-only page. Each drawer screen gets its own instance, passing
/// the repository call that fetches its content.
class InfoCubit<T> extends Cubit<InfoState<T>> {
  final Future<Either<Failure, T>> Function() _fetch;

  InfoCubit(this._fetch) : super(const InfoLoading()) {
    load();
  }

  Future<void> load() async {
    emit(const InfoLoading());
    final result = await _fetch();
    if (isClosed) return;
    emit(
      result.match(
        (failure) => InfoError(failure.message),
        (data) => InfoLoaded(data),
      ),
    );
  }
}
