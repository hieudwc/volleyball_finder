import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';

/// Chuyển document `courts/{courtId}/reviews/{userId}` ↔ [Review].
abstract final class ReviewModel {
  static Review fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final courtId = doc.reference.parent.parent?.id ?? '';
    final rating = (data['rating'] as num?)?.toInt() ?? 0;
    return Review(
      courtId: courtId,
      courtName: data['courtName'] as String? ?? '',
      userId: data['userId'] as String? ?? doc.id,
      userName: data['userName'] as String? ?? '',
      userAvatar: _nonEmpty(data['userAvatar']),
      rating: rating.clamp(1, 5),
      comment: data['comment'] as String? ?? '',
      status: data['status'] == ReviewStatus.hidden.name
          ? ReviewStatus.hidden
          : ReviewStatus.visible,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  static String? _nonEmpty(Object? v) =>
      v is String && v.trim().isNotEmpty ? v : null;
}
