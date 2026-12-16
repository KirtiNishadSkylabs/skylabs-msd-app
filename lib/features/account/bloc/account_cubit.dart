import 'package:bloc/bloc.dart';

import '../model/account_profile.dart';
import '../model/dashboard_summary.dart';
import '../model/repositories/account_repository.dart';

sealed class AccountState {
  const AccountState();
}

final class AccountLoading extends AccountState {
  const AccountLoading();
}

final class AccountLoaded extends AccountState {
  final AccountProfile profile;
  final DashboardSummary summary;
  const AccountLoaded(this.profile, this.summary);
}

final class AccountError extends AccountState {
  final String message;
  const AccountError(this.message);
}

/// Loads the profile and the dashboard numbers together for the account page.
class AccountCubit extends Cubit<AccountState> {
  final AccountRepository repository;

  AccountCubit({required this.repository}) : super(const AccountLoading()) {
    load();
  }

  Future<void> load() async {
    // Keep showing the old data while refreshing; spinner only on first load.
    if (state is! AccountLoaded) emit(const AccountLoading());
    // Started together so the two requests run in parallel.
    final profileRequest = repository.getProfile();
    final summaryRequest = repository.getDashboardSummary();
    final profile = await profileRequest;
    final summary = await summaryRequest;
    if (isClosed) return;

    emit(
      profile.match(
        (failure) => AccountError(failure.message),
        (p) => AccountLoaded(
          p,
          // The numbers are a nice-to-have: show zeros if only they failed.
          summary.getOrElse((_) => const DashboardSummary()),
        ),
      ),
    );
  }
}
