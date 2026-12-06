import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';

/// Vị trí thi đấu bóng chuyền.
enum PlayerPosition {
  setter,
  outsideHitter,
  opposite,
  middleBlocker,
  libero;

  String get label => switch (this) {
    PlayerPosition.setter => AppStrings.positionSetter,
    PlayerPosition.outsideHitter => AppStrings.positionOutside,
    PlayerPosition.opposite => AppStrings.positionOpposite,
    PlayerPosition.middleBlocker => AppStrings.positionMiddle,
    PlayerPosition.libero => AppStrings.positionLibero,
  };
}

/// Trình độ tự đánh giá.
enum SkillLevel {
  beginner,
  intermediate,
  advanced;

  String get label => switch (this) {
    SkillLevel.beginner => AppStrings.skillBeginner,
    SkillLevel.intermediate => AppStrings.skillIntermediate,
    SkillLevel.advanced => AppStrings.skillAdvanced,
  };
}

/// Hồ sơ người dùng lưu ở `users/{uid}`.
class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.displayName,
    this.email,
    this.photoUrl,
    this.phone,
    this.positions = const [],
    this.skillLevel,
    this.city = '',
    this.district = '',
    this.role = 'user',
  });

  final String uid;
  final String displayName;
  final String? email;
  final String? photoUrl;

  /// SĐT/Zalo người dùng tự nhập (dùng khi ghép kèo), không dùng để đăng nhập.
  final String? phone;
  final List<PlayerPosition> positions;
  final SkillLevel? skillLevel;
  final String city;
  final String district;

  /// `user` / `owner` / `admin`. Chỉ admin đặt được, app không tự sửa.
  final String role;

  /// Chữ viết tắt cho avatar, vd. "Đức Hiếu" → "ĐH".
  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[parts.length - 2][0] + parts.last[0]).toUpperCase();
  }

  /// "Cầu Giấy, Hà Nội" hoặc chuỗi rỗng.
  String get area =>
      [district, city].where((s) => s.trim().isNotEmpty).join(', ');

  UserProfile copyWith({
    String? displayName,
    String? phone,
    bool clearPhone = false,
    List<PlayerPosition>? positions,
    SkillLevel? skillLevel,
    bool clearSkillLevel = false,
    String? city,
    String? district,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      photoUrl: photoUrl,
      phone: clearPhone ? null : (phone ?? this.phone),
      positions: positions ?? this.positions,
      skillLevel: clearSkillLevel ? null : (skillLevel ?? this.skillLevel),
      city: city ?? this.city,
      district: district ?? this.district,
      role: role,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    displayName,
    email,
    photoUrl,
    phone,
    positions,
    skillLevel,
    city,
    district,
    role,
  ];
}
