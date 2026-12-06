import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Chuyển đổi giữa document `users/{uid}` và [UserProfile].
abstract final class UserProfileModel {
  static UserProfile fromMap(String uid, Map<String, dynamic> data) {
    String? text(Object? v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    T? byName<T extends Enum>(List<T> values, Object? name) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      return null;
    }

    final rawPositions = data['positions'];
    return UserProfile(
      uid: uid,
      displayName: text(data['displayName']) ?? '',
      email: text(data['email']),
      photoUrl: text(data['avatarUrl']),
      phone: text(data['phone']),
      positions: [
        if (rawPositions is List)
          for (final p in rawPositions) ?byName(PlayerPosition.values, p),
      ],
      skillLevel: byName(SkillLevel.values, data['skillLevel']),
      city: text(data['city']) ?? '',
      district: text(data['district']) ?? '',
      role: text(data['role']) ?? 'user',
    );
  }

  /// Trường người dùng được phép sửa (không gồm role, email, createdAt).
  static Map<String, dynamic> editableFields(UserProfile p) => {
    'displayName': p.displayName.trim(),
    'phone': p.phone?.trim().isEmpty ?? true ? null : p.phone!.trim(),
    'positions': [for (final pos in p.positions) pos.name],
    'skillLevel': p.skillLevel?.name,
    'city': p.city.trim(),
    'district': p.district.trim(),
  };
}
