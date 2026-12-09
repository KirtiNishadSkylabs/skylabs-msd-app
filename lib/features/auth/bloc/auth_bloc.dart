import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../model/auth_model.dart';
import '../model/repositories/auth_repository.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<OnLogin>(_onLogin);
    on<OnVerifyOtp>(_onVerifyOtp);
    on<OnLogout>(_onLogout);
  }

  Future<void> _onLogout(OnLogout event, Emitter<AuthState> emit) async {
    emit(LogoutLoading());

    // The repository clears the local session whether or not the API call
    // succeeds, so the user is logged out on this device either way.
    await authRepository.logout();
    emit(LoggedOut());
  }

  Future<void> _onVerifyOtp(OnVerifyOtp event, Emitter<AuthState> emit) async {
    emit(OtpVerifyLoading());

    final result = await authRepository.verifyOtp(
      identifier: event.identifier,
      otp: event.otp,
    );

    result.match(
      (failure) => emit(OtpVerifyError(failure.message)),
      (response) => emit(OtpVerified(response)),
    );
  }

  Future<void> _onLogin(OnLogin event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final result = await authRepository.login(identifier: event.identifier);

    result.match(
      (failure) {
        emit(AuthError(failure.message));
      },
      (response) {
        emit(AuthSuccess(response));
      },
    );
  }
}
