import 'package:bloc/bloc.dart';

import '../model/repositories/account_repository.dart';

sealed class SupportState {
  const SupportState();
}

final class SupportIdle extends SupportState {
  const SupportIdle();
}

final class SupportSending extends SupportState {
  const SupportSending();
}

final class SupportSent extends SupportState {
  const SupportSent();
}

final class SupportFailed extends SupportState {
  final String message;
  const SupportFailed(this.message);
}

class SupportCubit extends Cubit<SupportState> {
  final AccountRepository repository;

  SupportCubit({required this.repository}) : super(const SupportIdle());

  Future<void> send({required String subject, required String message}) async {
    if (state is SupportSending) return;
    emit(const SupportSending());
    final result = await repository.sendSupportRequest(
      subject: subject.trim(),
      message: message.trim(),
    );
    if (isClosed) return;
    emit(
      result.match(
        (failure) => SupportFailed(failure.message),
        (_) => const SupportSent(),
      ),
    );
  }
}
