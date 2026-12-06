import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/reviews/data/fake_review_repository.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/presentation/cubit/court_reviews_cubit.dart';
import 'package:volleyball_finder/features/reviews/presentation/cubit/my_reviews_cubit.dart';
import 'package:volleyball_finder/features/reviews/presentation/cubit/review_form_cubit.dart';

void main() {
  // Sân mẫu court-hn-01: 4.8 điểm, 42 đánh giá; có 2 đánh giá mẫu.
  const courtId = 'court-hn-01';
  const uid = 'u1';

  late FakeCourtRepository courts;
  late FakeReviewRepository reviews;

  setUp(() {
    courts = FakeCourtRepository(simulatedDelay: Duration.zero);
    reviews = FakeReviewRepository(courts: courts, delay: Duration.zero);
  });

  ReviewFormCubit form() => ReviewFormCubit(
    reviewRepository: reviews,
    courtId: courtId,
    courtName: 'Nhà thi đấu Cầu Giấy',
    userId: uid,
    userName: 'Hiếu',
  );

  group('ReviewFormCubit', () {
    test(
      'chưa chọn sao thì không gửi được; quá 1000 ký tự cũng không',
      () async {
        final cubit = form();
        await cubit.load();
        expect(cubit.state.status, ReviewFormStatus.editing);
        expect(cubit.state.isEditing, isFalse);
        expect(cubit.state.canSubmit, isFalse);

        cubit.ratingChanged(4);
        expect(cubit.state.canSubmit, isTrue);

        cubit.commentChanged('a' * (Review.maxComment + 1));
        expect(cubit.state.commentTooLong, isTrue);
        expect(cubit.state.canSubmit, isFalse);
        await cubit.close();
      },
    );

    test('viết mới → điểm sân tăng 1 lượt; sửa → số lượt giữ nguyên', () async {
      final cubit = form();
      await cubit.load();
      cubit
        ..ratingChanged(1)
        ..commentChanged('  Sân hơi tối  ');
      await cubit.save();
      expect(cubit.state.status, ReviewFormStatus.saved);
      expect(cubit.state.result!.ratingCount, 43);
      expect(cubit.state.result!.ratingAvg, closeTo((4.8 * 42 + 1) / 43, 1e-9));
      final saved = await reviews.getMyReview(courtId, uid);
      expect(saved!.comment, 'Sân hơi tối');
      await cubit.close();

      // Mở lại: nạp đánh giá cũ để sửa.
      final edit = form();
      await edit.load();
      expect(edit.state.isEditing, isTrue);
      expect(edit.state.rating, 1);
      edit.ratingChanged(5);
      await edit.save();
      expect(edit.state.result!.ratingCount, 43);
      expect(edit.state.result!.ratingAvg, closeTo((4.8 * 42 + 5) / 43, 1e-9));
      expect((await courts.getCourtById(courtId))!.ratingCount, 43);
      await edit.close();
    });

    test('xóa → điểm sân trở lại như cũ', () async {
      final cubit = form();
      await cubit.load();
      cubit.ratingChanged(3);
      await cubit.save();
      await cubit.close();

      final edit = form();
      await edit.load();
      await edit.delete();
      expect(edit.state.status, ReviewFormStatus.deleted);
      expect(edit.state.result!.ratingCount, 42);
      expect(edit.state.result!.ratingAvg, closeTo(4.8, 1e-9));
      expect(await reviews.getMyReview(courtId, uid), isNull);
      await edit.close();
    });
  });

  group('CourtReviewsCubit', () {
    test('chưa đăng nhập: chỉ có đánh giá mẫu, mới trước', () async {
      final cubit = CourtReviewsCubit(
        reviewRepository: reviews,
        courtId: courtId,
      );
      await cubit.load();
      expect(cubit.state.status, CourtReviewsStatus.success);
      expect(cubit.state.myReview, isNull);
      expect(cubit.state.reviews.map((r) => r.userName), [
        'Minh Anh',
        'Tuấn Nguyễn',
      ]);
      await cubit.close();
    });

    test('đánh giá của mình tách riêng, không lặp trong danh sách', () async {
      await reviews.saveReview(
        courtId: courtId,
        courtName: 'Nhà thi đấu Cầu Giấy',
        userId: uid,
        userName: 'Hiếu',
        rating: 4,
        comment: '',
      );
      final cubit = CourtReviewsCubit(
        reviewRepository: reviews,
        courtId: courtId,
      );
      await cubit.load(userId: uid);
      expect(cubit.state.myReview?.userId, uid);
      expect(cubit.state.reviews, hasLength(2));
      expect(cubit.state.reviews.any((r) => r.userId == uid), isFalse);
      await cubit.close();
    });
  });

  test('MyReviewsCubit: chỉ đánh giá của người dùng', () async {
    final cubit = MyReviewsCubit(reviewRepository: reviews, userId: uid);
    await cubit.load();
    expect(cubit.state.status, MyReviewsStatus.success);
    expect(cubit.state.reviews, isEmpty);

    await reviews.saveReview(
      courtId: courtId,
      courtName: 'Nhà thi đấu Cầu Giấy',
      userId: uid,
      userName: 'Hiếu',
      rating: 5,
      comment: 'Tốt',
    );
    await cubit.load();
    expect(cubit.state.reviews.single.courtName, 'Nhà thi đấu Cầu Giấy');
    await cubit.close();
  });
}
