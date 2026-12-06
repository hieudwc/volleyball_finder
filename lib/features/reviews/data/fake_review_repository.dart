import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/reviews/domain/rating_math.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';

/// Đánh giá lưu trong bộ nhớ (chạy `USE_FAKE_DATA` và test). Cập nhật luôn
/// điểm sân trong [FakeCourtRepository] như transaction thật.
class FakeReviewRepository implements ReviewRepository {
  FakeReviewRepository({
    required FakeCourtRepository courts,
    this.delay = const Duration(milliseconds: 300),
    bool seedSamples = true,
  }) : _courts = courts {
    if (seedSamples) {
      for (final r in _samples) {
        _reviews['${r.courtId}/${r.userId}'] = r;
      }
    }
  }

  final FakeCourtRepository _courts;
  final Duration delay;

  /// Khóa: `courtId/userId`.
  final Map<String, Review> _reviews = {};

  /// Vài đánh giá mẫu để màn chi tiết có nội dung (đã tính trong điểm mẫu
  /// của sân, nên không cộng thêm vào điểm).
  static final List<Review> _samples = [
    Review(
      courtId: 'court-hn-01',
      courtName: 'Nhà thi đấu Cầu Giấy',
      userId: 'sample-minh',
      userName: 'Minh Anh',
      rating: 5,
      comment:
          'Sân gỗ đẹp, đèn sáng, có chỗ gửi xe rộng. Tối thứ 5 hơi đông nên '
          'đặt trước.',
      createdAt: DateTime(2026, 11, 20, 20),
      updatedAt: DateTime(2026, 11, 20, 20),
    ),
    Review(
      courtId: 'court-hn-01',
      courtName: 'Nhà thi đấu Cầu Giấy',
      userId: 'sample-tuan',
      userName: 'Tuấn Nguyễn',
      rating: 4,
      comment: 'Giá hơi cao nhưng sân chất lượng, nhà vệ sinh sạch.',
      createdAt: DateTime(2026, 11, 2, 19),
      updatedAt: DateTime(2026, 11, 2, 19),
    ),
  ];

  @override
  Future<List<Review>> getCourtReviews(String courtId, {int limit = 20}) async {
    await Future<void>.delayed(delay);
    final list =
        _reviews.values
            .where(
              (r) => r.courtId == courtId && r.status == ReviewStatus.visible,
            )
            .toList()
          ..sort(_newestFirst);
    return list.take(limit).toList();
  }

  @override
  Future<Review?> getMyReview(String courtId, String userId) async {
    await Future<void>.delayed(delay);
    return _reviews['$courtId/$userId'];
  }

  @override
  Future<List<Review>> getUserReviews(String userId) async {
    await Future<void>.delayed(delay);
    return _reviews.values.where((r) => r.userId == userId).toList()
      ..sort(_newestFirst);
  }

  @override
  Future<CourtRatingUpdate> saveReview({
    required String courtId,
    required String courtName,
    required String userId,
    required String userName,
    String? userAvatar,
    required int rating,
    required String comment,
  }) async {
    await Future<void>.delayed(delay);
    final key = '$courtId/$userId';
    final old = _reviews[key];
    final now = DateTime.now();
    _reviews[key] = Review(
      courtId: courtId,
      courtName: courtName,
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
      rating: rating,
      comment: comment,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    return _updateCourt(courtId, before: old?.rating, after: rating);
  }

  @override
  Future<CourtRatingUpdate> deleteReview(String courtId, String userId) async {
    await Future<void>.delayed(delay);
    final old = _reviews.remove('$courtId/$userId');
    return _updateCourt(courtId, before: old?.rating);
  }

  CourtRatingUpdate _updateCourt(String courtId, {int? before, int? after}) {
    final court = _courts.courtNow(courtId);
    final current = RatingAggregate(
      sum: (court?.ratingAvg ?? 0) * (court?.ratingCount ?? 0),
      count: court?.ratingCount ?? 0,
    );
    final agg = (before == null && after == null)
        ? current
        : current.apply(before: before, after: after);
    _courts.setRating(courtId, avg: agg.avg, count: agg.count);
    return CourtRatingUpdate(ratingAvg: agg.avg, ratingCount: agg.count);
  }

  static int _newestFirst(Review a, Review b) =>
      (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0));
}
