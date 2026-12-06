import 'package:equatable/equatable.dart';

enum ReviewStatus { visible, hidden }

/// Đánh giá của một người cho một sân (`courts/{courtId}/reviews/{userId}`).
/// Mỗi người chỉ có một đánh giá mỗi sân; viết lại là sửa.
class Review extends Equatable {
  const Review({
    required this.courtId,
    required this.courtName,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    this.comment = '',
    this.status = ReviewStatus.visible,
    this.createdAt,
    this.updatedAt,
  });

  static const maxComment = 1000;

  final String courtId;

  /// Lưu lặp tên sân để màn "Đánh giá của tôi" không phải đọc từng sân.
  final String courtName;
  final String userId;
  final String userName;
  final String? userAvatar;

  /// 1–5 sao.
  final int rating;
  final String comment;
  final ReviewStatus status;

  /// `null` khi vừa ghi, server chưa trả thời gian.
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get wasEdited =>
      createdAt != null &&
      updatedAt != null &&
      updatedAt!.difference(createdAt!).inMinutes >= 1;

  @override
  List<Object?> get props => [
    courtId,
    courtName,
    userId,
    userName,
    userAvatar,
    rating,
    comment,
    status,
    createdAt,
    updatedAt,
  ];
}
