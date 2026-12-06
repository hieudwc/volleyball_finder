import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';

enum CourtReviewsStatus { loading, success, failure }

class CourtReviewsState extends Equatable {
  const CourtReviewsState({
    this.status = CourtReviewsStatus.loading,
    this.reviews = const [],
    this.myReview,
  });

  final CourtReviewsStatus status;

  /// Đánh giá của người khác (đã bỏ đánh giá của mình), mới trước.
  final List<Review> reviews;

  /// Đánh giá của người đang đăng nhập (kể cả đang bị ẩn).
  final Review? myReview;

  @override
  List<Object?> get props => [status, reviews, myReview];
}

/// Đánh giá hiển thị ở trang chi tiết sân.
class CourtReviewsCubit extends Cubit<CourtReviewsState> {
  CourtReviewsCubit({
    required ReviewRepository reviewRepository,
    required this.courtId,
  }) : _reviews = reviewRepository,
       super(const CourtReviewsState());

  final ReviewRepository _reviews;
  final String courtId;
  String? _userId;

  /// Tải (lại) đánh giá; [userId] là người đang đăng nhập, `null` nếu chưa.
  Future<void> load({String? userId}) async {
    _userId = userId;
    if (state.status != CourtReviewsStatus.success) {
      emit(const CourtReviewsState());
    }
    try {
      final results = await Future.wait([
        _reviews.getCourtReviews(courtId),
        if (userId != null) _reviews.getMyReview(courtId, userId),
      ]);
      if (isClosed || userId != _userId) return;
      final all = results[0]! as List<Review>;
      emit(
        CourtReviewsState(
          status: CourtReviewsStatus.success,
          reviews: [
            for (final r in all)
              if (r.userId != userId) r,
          ],
          myReview: userId == null ? null : results[1] as Review?,
        ),
      );
    } catch (e) {
      developer.log('Không tải được đánh giá: $e', name: 'Reviews');
      if (!isClosed) {
        emit(
          CourtReviewsState(
            status: CourtReviewsStatus.failure,
            reviews: state.reviews,
            myReview: state.myReview,
          ),
        );
      }
    }
  }

  Future<void> reload() => load(userId: _userId);
}
