import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:volleyball_finder/features/auth/domain/auth_failure.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/domain/auth_user.dart';

/// Đăng nhập bằng Firebase Auth: Google và Email/mật khẩu.
///
/// Android lấy cấu hình Google từ `google-services.json` (cần OAuth client
/// loại web, có sẵn sau khi bật Google trên Firebase Console và tải lại file).
/// Web dùng popup của Firebase.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? FirebaseAuth.instance,
      _google = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _googleInit;

  static AuthUser? _map(User? user) => user == null
      ? null
      : AuthUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );

  @override
  Stream<AuthUser?> authStateChanges() => _auth.userChanges().map(_map);

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<void> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        await _auth.signInWithPopup(GoogleAuthProvider());
        return;
      }
      // google_sign_in 7: phải initialize đúng một lần trước khi dùng.
      await (_googleInit ??= _google.initialize());
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException(
          AuthError.googleNotConfigured,
          'idToken null',
        );
      }
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    } on GoogleSignInException catch (e) {
      throw AuthException(switch (e.code) {
        GoogleSignInExceptionCode.canceled => AuthError.cancelled,
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError =>
          AuthError.googleNotConfigured,
        _ => AuthError.unknown,
      }, e.description);
    } on FirebaseAuthException catch (e) {
      throw _fromFirebase(e);
    }
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) => _guard(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  @override
  Future<void> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(displayName.trim());
    await credential.user?.reload();
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> signOut() async {
    if (!kIsWeb && _googleInit != null) {
      try {
        await _google.signOut();
      } catch (_) {
        // Không chặn đăng xuất Firebase nếu Google lỗi.
      }
    }
    await _auth.signOut();
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw _fromFirebase(e);
    }
  }

  static AuthException _fromFirebase(FirebaseAuthException e) {
    final error = switch (e.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-login-credentials' => AuthError.invalidCredentials,
      'email-already-in-use' ||
      'account-exists-with-different-credential' => AuthError.emailInUse,
      'weak-password' => AuthError.weakPassword,
      'invalid-email' => AuthError.invalidEmail,
      'user-disabled' => AuthError.userDisabled,
      'too-many-requests' => AuthError.tooManyRequests,
      'network-request-failed' => AuthError.network,
      'operation-not-allowed' => AuthError.providerDisabled,
      'popup-closed-by-user' ||
      'cancelled-popup-request' => AuthError.cancelled,
      _ => AuthError.unknown,
    };
    return AuthException(error, '${e.code}: ${e.message}');
  }
}
