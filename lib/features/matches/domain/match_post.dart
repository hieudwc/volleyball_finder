import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Trạng thái kèo lưu trên Firestore. "Đã kết thúc" không lưu mà suy ra từ
/// [MatchPost.endAt] (gói Spark không có Function chạy định kỳ).
enum MatchStatus { open, full, cancelled }

/// Một bài kèo: "Thiếu 2 người, 19h Thứ 5, sân X, trình trung bình,
/// 50k/người". Lưu ở `matches/{id}`.
///
/// Tên lớp không dùng `Match` vì trùng với `Match` của `dart:core`.
class MatchPost extends Equatable {
  const MatchPost({
    required this.id,
    required this.hostId,
    required this.hostName,
    this.hostAvatar,
    this.contactPhone,
    required this.courtId,
    required this.courtName,
    this.city = '',
    this.district = '',
    required this.startAt,
    required this.endAt,
    this.skillLevel,
    required this.slotsNeeded,
    this.slotsFilled = 0,
    this.memberIds = const [],
    this.pricePerPerson = 0,
    this.note = '',
    this.status = MatchStatus.open,
    this.createdAt,
  });

  static const maxSlots = 20;
  static const maxNote = 500;
  static const maxPrice = 1000000;

  final String id;
  final String hostId;
  final String hostName;
  final String? hostAvatar;

  /// SĐT/Zalo để người tham gia liên hệ chủ kèo (không bắt buộc).
  final String? contactPhone;

  final String courtId;
  final String courtName;
  final String city;
  final String district;
  final DateTime startAt;
  final DateTime endAt;

  /// `null` = mọi trình độ.
  final SkillLevel? skillLevel;

  /// Số người còn thiếu lúc đăng (không tính chủ kèo).
  final int slotsNeeded;

  /// Số người đã tham gia (= `memberIds.length`).
  final int slotsFilled;

  /// Uid người đã tham gia (không gồm chủ kèo), để lọc "Kèo của tôi".
  final List<String> memberIds;

  /// VND mỗi người, 0 = miễn phí/chia sau.
  final int pricePerPerson;
  final String note;
  final MatchStatus status;
  final DateTime? createdAt;

  int get slotsLeft => (slotsNeeded - slotsFilled).clamp(0, slotsNeeded);
  bool get isFull => status == MatchStatus.full || slotsLeft == 0;
  bool get isCancelled => status == MatchStatus.cancelled;

  bool hasStarted(DateTime now) => !now.isBefore(startAt);
  bool hasEnded(DateTime now) => !now.isBefore(endAt);

  bool isHost(String? uid) => uid != null && uid == hostId;
  bool isMember(String? uid) => uid != null && memberIds.contains(uid);

  /// Người [uid] còn tham gia được không (chưa tính đăng nhập).
  bool canJoin(String? uid, DateTime now) =>
      !isCancelled &&
      !isFull &&
      !hasStarted(now) &&
      !isHost(uid) &&
      !isMember(uid);

  @override
  List<Object?> get props => [
    id,
    hostId,
    hostName,
    hostAvatar,
    contactPhone,
    courtId,
    courtName,
    city,
    district,
    startAt,
    endAt,
    skillLevel,
    slotsNeeded,
    slotsFilled,
    memberIds,
    pricePerPerson,
    note,
    status,
    createdAt,
  ];
}

/// Người tham gia kèo (`matches/{id}/participants/{uid}`).
class MatchParticipant extends Equatable {
  const MatchParticipant({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.joinedAt,
    this.paid = false,
  });

  final String userId;
  final String name;
  final String? avatarUrl;
  final DateTime? joinedAt;

  /// Đã đóng tiền cho chủ kèo (chủ kèo đánh dấu).
  final bool paid;

  @override
  List<Object?> get props => [userId, name, avatarUrl, joinedAt, paid];
}

/// Dữ liệu để đăng kèo mới.
class MatchDraft extends Equatable {
  const MatchDraft({
    required this.hostId,
    required this.hostName,
    this.hostAvatar,
    this.contactPhone,
    required this.courtId,
    required this.courtName,
    required this.city,
    required this.district,
    required this.startAt,
    required this.endAt,
    this.skillLevel,
    required this.slotsNeeded,
    required this.pricePerPerson,
    this.note = '',
  });

  final String hostId;
  final String hostName;
  final String? hostAvatar;
  final String? contactPhone;
  final String courtId;
  final String courtName;
  final String city;
  final String district;
  final DateTime startAt;
  final DateTime endAt;
  final SkillLevel? skillLevel;
  final int slotsNeeded;
  final int pricePerPerson;
  final String note;

  @override
  List<Object?> get props => [
    hostId,
    hostName,
    hostAvatar,
    contactPhone,
    courtId,
    courtName,
    city,
    district,
    startAt,
    endAt,
    skillLevel,
    slotsNeeded,
    pricePerPerson,
    note,
  ];
}
