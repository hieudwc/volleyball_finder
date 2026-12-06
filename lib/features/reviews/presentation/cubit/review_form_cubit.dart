import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';

enum ReviewFormStatus { loading, editing, saving, saved, deleted, failure }

class ReviewFormState extends Equatable {
  const ReviewFormState({
    this.status = ReviewFormStatus.loading,
    this.rating = 0,
    this.comment = '',
    this.existing,
    this.result,
  });

  final ReviewFormStatus status;

  /// 0 = chưa chọn sao.
  final int rating;
  final String comment;

  /// Đánh giá cũ của người này (đang sửa), `null` nếu viết mới.
  final Review? existing;

  /// Điểm mới của sân sau khi lưu/xóa.
  final CourtRatingUpdate? result;

  bool get isEditing => existing != null;
  bool get isBusy =>
      status == ReviewFormStatus.loading || status == ReviewFormStatus.saving;
  bool get commentTooLong => comment.trim().length > Review.maxComment;
  bool get canSubmit => !isBusy && rating >= 1 && !commentTooLong;

  ReviewFormState copyWith({
    ReviewFormStatus? status,
    int? rating,
    String? comment,
    Review? existing,
    CourtRatingUpdate? result,
  }) {
    return ReviewFormState(
      status: status ?? this.status,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      existing: existing ?? this.existing,
      result: result ?? this.result,
    );
  }

  @override
  List<Object?> get props => [status, rating, comment, existing, result];
}

/// Form viết/sửa/xóa đánh giá của người đang đăng nhập cho một sân.
class ReviewFormCubit extends Cubit<ReviewFormState> {
  ReviewFormCubit({
    required ReviewRepository reviewRepository,
    required this.courtId,
    required this.courtName,
    required this.userId,
    required this.userName,
    this.userAvatar,
  }) : _reviews = reviewRepository,
       super(const ReviewFormState());

  final ReviewRepository _reviews;
  final String courtId;
  final String courtName;
  final String userId;
  final String userName;
  final String? userAvatar;

  /// Nạp đánh giá cũ (nếu có) để sửa.
  Future<void> load() async {
    try {
      final existing = await _reviews.getMyReview(courtId, userId);
      if (isClosed) return;
      emit(
        ReviewFormState(
          status: ReviewFormStatus.editing,
          rating: existing?.rating ?? state.rating,
          comment: existing?.comment ?? state.comment,
          existing: existing,
        ),
      );
    } catch (e) {
      developer.log('Không tải được đánh giá cũ: $e', name: 'Reviews');
      // Vẫn cho viết; nếu thật ra đã có đánh giá thì lưu sẽ thành sửa.
      if (!isClosed) emit(state.copyWith(status: ReviewFormStatus.editing));
    }
  }

  void ratingChanged(int rating) {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        rating: rating.clamp(1, 5),
        status: ReviewFormStatus.editing,
      ),
    );
  }

  void commentChanged(String comment) {
    emit(state.copyWith(comment: comment, status: ReviewFormStatus.editing));
  }

  Future<void> save() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(status: ReviewFormStatus.saving));
    try {
      final result = await _reviews.saveReview(
        courtId: courtId,
        courtName: courtName,
        userId: userId,
        userName: userName,
        userAvatar: userAvatar,
        rating: state.rating,
        comment: state.comment.trim(),
      );
      if (!isClosed) {
        emit(state.copyWith(status: ReviewFormStatus.saved, result: result));
      }
    } catch (e) {
      developer.log('Không lưu được đánh giá: $e', name: 'Reviews');
      if (!isClosed) emit(state.copyWith(status: ReviewFormStatus.failure));
    }
  }

  Future<void> delete() async {
    if (!state.isEditing || state.isBusy) return;
    emit(state.copyWith(status: ReviewFormStatus.saving));
    try {
      final result = await _reviews.deleteReview(courtId, userId);
      if (!isClosed) {
        emit(state.copyWith(status: ReviewFormStatus.deleted, result: result));
      }
    } catch (e) {
      developer.log('Không xóa được đánh giá: $e', name: 'Reviews');
      if (!isClosed) emit(state.copyWith(status: ReviewFormStatus.failure));
    }
  }
}

/// Kết quả màn viết đánh giá trả về cho màn gọi (qua `Navigator.pop`).
class ReviewFormResult {
  const ReviewFormResult({required this.update, required this.deleted});

  final CourtRatingUpdate update;
  final bool deleted;
}
