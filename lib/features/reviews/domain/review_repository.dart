import 'package:volleyball_finder/features/reviews/domain/review.dart';

/// Kết quả sau khi ghi/xóa đánh giá: điểm mới của sân để cập nhật màn hình.
class CourtRatingUpdate {
  const CourtRatingUpdate({required this.ratingAvg, required this.ratingCount});

  final double ratingAvg;
  final int ratingCount;
}

abstract interface class ReviewRepository {
  /// Đánh giá đang hiển thị của sân, mới cập nhật trước.
  Future<List<Review>> getCourtReviews(String courtId, {int limit = 20});

  /// Đánh giá của [userId] cho sân, `null` nếu chưa có.
  Future<Review?> getMyReview(String courtId, String userId);

  /// Tất cả đánh giá của [userId], mới cập nhật trước.
  Future<List<Review>> getUserReviews(String userId);

  /// Tạo hoặc sửa đánh giá, đồng thời cập nhật điểm của sân (một transaction).
  Future<CourtRatingUpdate> saveReview({
    required String courtId,
    required String courtName,
    required String userId,
    required String userName,
    String? userAvatar,
    required int rating,
    required String comment,
  });

  /// Xóa đánh giá của [userId] và trừ điểm khỏi sân.
  Future<CourtRatingUpdate> deleteReview(String courtId, String userId);
}
