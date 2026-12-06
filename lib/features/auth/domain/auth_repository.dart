import 'package:volleyball_finder/features/auth/domain/auth_user.dart';

/// Đăng nhập/đăng ký/đăng xuất. Lỗi được ném dưới dạng `AuthException`.
abstract interface class AuthRepository {
  /// Phát `null` khi chưa đăng nhập, phát [AuthUser] khi đã đăng nhập.
  Stream<AuthUser?> authStateChanges();

  AuthUser? get currentUser;

  Future<void> signInWithGoogle();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}
