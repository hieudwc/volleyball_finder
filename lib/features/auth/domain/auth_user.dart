import 'package:equatable/equatable.dart';

/// Người dùng đã đăng nhập (thông tin từ Firebase Auth, không phụ thuộc SDK).
class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl];
}
