/// Lý do đăng nhập/đăng ký thất bại, đã chuẩn hóa khỏi mã lỗi của Firebase.
enum AuthError {
  /// Người dùng tự đóng hộp chọn tài khoản Google (không cần báo lỗi).
  cancelled,
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  userDisabled,
  tooManyRequests,
  network,

  /// Phương thức đăng nhập chưa bật trên Firebase Console.
  providerDisabled,

  /// Thiếu cấu hình Google Sign-In (SHA-1, OAuth client...).
  googleNotConfigured,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.error, [this.detail]);

  final AuthError error;

  /// Thông tin gốc để log/debug, không hiển thị cho người dùng.
  final String? detail;

  @override
  String toString() =>
      'AuthException($error${detail == null ? '' : ': $detail'})';
}
