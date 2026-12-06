import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/features/auth/domain/auth_user.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

enum AuthStatus {
  /// Đang kiểm tra phiên đăng nhập lúc mở app.
  unknown,
  unauthenticated,
  authenticated,
}

class AuthState extends Equatable {
  const AuthState({this.status = AuthStatus.unknown, this.user, this.profile});

  final AuthStatus status;
  final AuthUser? user;

  /// Hồ sơ `users/{uid}`; có thể `null` trong lúc đang tạo/tải.
  final UserProfile? profile;

  bool get isSignedIn => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, user, profile];
}
