import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/auth/domain/auth_failure.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';

enum SignInStatus { idle, submitting, success, resetSent, failure }

class SignInState extends Equatable {
  const SignInState({this.status = SignInStatus.idle, this.error});

  final SignInStatus status;
  final AuthError? error;

  bool get isSubmitting => status == SignInStatus.submitting;

  @override
  List<Object?> get props => [status, error];
}

/// Xử lý các nút đăng nhập/đăng ký trên màn đăng nhập.
class SignInCubit extends Cubit<SignInState> {
  SignInCubit({required AuthRepository authRepository})
    : _auth = authRepository,
      super(const SignInState());

  final AuthRepository _auth;

  Future<void> signInWithGoogle() => _run(_auth.signInWithGoogle);

  Future<void> signInWithEmail(String email, String password) =>
      _run(() => _auth.signInWithEmail(email: email, password: password));

  Future<void> register(String name, String email, String password) => _run(
    () => _auth.registerWithEmail(
      displayName: name,
      email: email,
      password: password,
    ),
  );

  Future<void> sendPasswordReset(String email) => _run(
    () => _auth.sendPasswordReset(email),
    onSuccess: SignInStatus.resetSent,
  );

  Future<void> _run(
    Future<void> Function() action, {
    SignInStatus onSuccess = SignInStatus.success,
  }) async {
    if (state.isSubmitting) return;
    emit(const SignInState(status: SignInStatus.submitting));
    try {
      await action();
      if (!isClosed) emit(SignInState(status: onSuccess));
    } on AuthException catch (e) {
      if (isClosed) return;
      // Người dùng tự hủy chọn tài khoản: quay về trạng thái chờ, không báo lỗi.
      emit(
        e.error == AuthError.cancelled
            ? const SignInState()
            : SignInState(status: SignInStatus.failure, error: e.error),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          const SignInState(
            status: SignInStatus.failure,
            error: AuthError.unknown,
          ),
        );
      }
    }
  }
}
