import 'package:volleyball_finder/features/auth/domain/auth_user.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Hồ sơ người dùng (`users/{uid}`).
abstract interface class ProfileRepository {
  /// Theo dõi hồ sơ; phát `null` nếu chưa có.
  Stream<UserProfile?> watchProfile(String uid);

  /// Tạo hồ sơ từ thông tin đăng nhập nếu chưa có, trả về hồ sơ hiện tại.
  Future<UserProfile> ensureProfile(AuthUser user);

  /// Lưu các trường người dùng được phép sửa (không gồm role, email).
  Future<void> updateProfile(UserProfile profile);
}
