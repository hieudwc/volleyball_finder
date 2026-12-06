import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/reviews/data/review_model.dart';
import 'package:volleyball_finder/features/reviews/domain/rating_math.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';

/// Đánh giá ở `courts/{courtId}/reviews/{userId}`.
///
/// Gói Spark không có Cloud Functions, nên điểm của sân (`ratingSum`,
/// `ratingCount`, `ratingAvg`) được cập nhật cùng transaction với đánh giá;
/// Security Rules kiểm tra phép tính khớp với số sao vừa ghi.
class FirestoreReviewRepository implements ReviewRepository {
  FirestoreReviewRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _court(String courtId) =>
      _firestore.collection('courts').doc(courtId);

  DocumentReference<Map<String, dynamic>> _review(
    String courtId,
    String userId,
  ) => _court(courtId).collection('reviews').doc(userId);

  @override
  Future<List<Review>> getCourtReviews(String courtId, {int limit = 20}) async {
    final snap = await _court(courtId)
        .collection('reviews')
        .where('status', isEqualTo: ReviewStatus.visible.name)
        .orderBy('updatedAt', descending: true)
        .limit(limit)
        .get();
    return [for (final doc in snap.docs) ReviewModel.fromDoc(doc)];
  }

  @override
  Future<Review?> getMyReview(String courtId, String userId) async {
    final doc = await _review(courtId, userId).get();
    return doc.exists ? ReviewModel.fromDoc(doc) : null;
  }

  @override
  Future<List<Review>> getUserReviews(String userId) async {
    final snap = await _firestore
        .collectionGroup('reviews')
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .get();
    return [for (final doc in snap.docs) ReviewModel.fromDoc(doc)];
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
  }) {
    final courtRef = _court(courtId);
    final reviewRef = _review(courtId, userId);
    return _firestore.runTransaction((tx) async {
      final courtSnap = await tx.get(courtRef);
      final reviewSnap = await tx.get(reviewRef);
      if (!courtSnap.exists) throw StateError('Sân không tồn tại');

      final before = reviewSnap.exists
          ? (reviewSnap.data()!['rating'] as num).toInt()
          : null;
      final agg = RatingAggregate.fromCourtData(
        courtSnap.data()!,
      ).apply(before: before, after: rating);

      final now = FieldValue.serverTimestamp();
      final fields = <String, Object?>{
        'courtName': courtName,
        'userName': userName,
        'userAvatar': userAvatar,
        'rating': rating,
        'comment': comment,
        'updatedAt': now,
      };
      if (reviewSnap.exists) {
        tx.update(reviewRef, fields);
      } else {
        tx.set(reviewRef, {
          ...fields,
          'userId': userId,
          'photos': const <String>[],
          'status': ReviewStatus.visible.name,
          'createdAt': now,
        });
      }
      tx.update(courtRef, agg.toCourtFields());
      return CourtRatingUpdate(ratingAvg: agg.avg, ratingCount: agg.count);
    });
  }

  @override
  Future<CourtRatingUpdate> deleteReview(String courtId, String userId) {
    final courtRef = _court(courtId);
    final reviewRef = _review(courtId, userId);
    return _firestore.runTransaction((tx) async {
      final courtSnap = await tx.get(courtRef);
      final reviewSnap = await tx.get(reviewRef);
      final current = RatingAggregate.fromCourtData(courtSnap.data() ?? {});
      if (!reviewSnap.exists) {
        return CourtRatingUpdate(
          ratingAvg: current.avg,
          ratingCount: current.count,
        );
      }
      final before = (reviewSnap.data()!['rating'] as num).toInt();
      final agg = current.apply(before: before);
      tx.delete(reviewRef);
      tx.update(courtRef, agg.toCourtFields());
      return CourtRatingUpdate(ratingAvg: agg.avg, ratingCount: agg.count);
    });
  }
}
