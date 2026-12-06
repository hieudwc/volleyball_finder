import 'dart:async';

import 'package:volleyball_finder/features/auth/domain/auth_failure.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/domain/auth_user.dart';

/// Đăng nhập giả trong bộ nhớ (chạy offline với USE_FAKE_DATA, và cho test).
///
/// - Google: luôn thành công với tài khoản demo.
/// - Email: tài khoản đã đăng ký trong phiên; mật khẩu sai → lỗi.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;
  final _controller = StreamController<AuthUser?>.broadcast();
  final Map<String, ({String password, AuthUser user})> _accounts = {};
  AuthUser? _current;

  static const demoGoogleUser = AuthUser(
    uid: 'demo-google',
    email: 'demo@gmail.com',
    displayName: 'Người dùng demo',
  );

  void _set(AuthUser? user) {
    _current = user;
    _controller.add(user);
  }

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  AuthUser? get currentUser => _current;

  @override
  Future<void> signInWithGoogle() async {
    await Future<void>.delayed(delay);
    _set(demoGoogleUser);
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AuthException(AuthError.invalidCredentials);
    }
    _set(account.user);
  }

  @override
  Future<void> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException(AuthError.emailInUse);
    }
    if (password.length < 6) throw const AuthException(AuthError.weakPassword);
    final user = AuthUser(
      uid: 'fake-${_accounts.length + 1}',
      email: key,
      displayName: displayName.trim(),
    );
    _accounts[key] = (password: password, user: user);
    _set(user);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(delay);
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(delay);
    _set(null);
  }
}
