import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';

enum MyReviewsStatus { loading, success, failure }

class MyReviewsState extends Equatable {
  const MyReviewsState({
    this.status = MyReviewsStatus.loading,
    this.reviews = const [],
  });

  final MyReviewsStatus status;
  final List<Review> reviews;

  @override
  List<Object?> get props => [status, reviews];
}

/// Màn "Đánh giá của tôi".
class MyReviewsCubit extends Cubit<MyReviewsState> {
  MyReviewsCubit({
    required ReviewRepository reviewRepository,
    required this.userId,
  }) : _reviews = reviewRepository,
       super(const MyReviewsState());

  final ReviewRepository _reviews;
  final String userId;

  Future<void> load() async {
    if (state.status == MyReviewsStatus.failure) {
      emit(const MyReviewsState());
    }
    try {
      final reviews = await _reviews.getUserReviews(userId);
      if (!isClosed) {
        emit(MyReviewsState(status: MyReviewsStatus.success, reviews: reviews));
      }
    } catch (e) {
      developer.log('Không tải được đánh giá của tôi: $e', name: 'Reviews');
      if (!isClosed) {
        emit(
          MyReviewsState(
            status: MyReviewsStatus.failure,
            reviews: state.reviews,
          ),
        );
      }
    }
  }
}
