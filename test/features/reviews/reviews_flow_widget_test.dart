import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/app/app.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/app/router.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/reviews/presentation/widgets/star_rating.dart';

/// Luồng Đánh giá trên toàn app với dữ liệu giả (không cần Firebase).
void main() {
  const courtName = 'Nhà thi đấu Cầu Giấy'; // 4.8 điểm, 42 đánh giá

  setUp(() async {
    await GetIt.instance.reset();
    setupDependencies(useFakeData: true);
  });

  /// Chờ dữ liệu giả (trễ 300–500ms) rồi chờ animation xong.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Future<void> openCourt(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Router toàn cục giữ màn của test trước: quay về danh sách sân.
    appRouter.go('/courts');
    await tester.pumpWidget(const VolleyballFinderApp());
    await settle(tester);
    await tester.tap(find.text(courtName).first);
    await settle(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Finder starInput(int i) => find
      .descendant(
        of: find.byType(StarRatingInput),
        matching: find.byType(InkResponse),
      )
      .at(i - 1);

  testWidgets(
    'chưa đăng nhập → đăng nhập → viết, sửa rồi xóa đánh giá; điểm sân đổi theo',
    (tester) async {
      await openCourt(tester);
      await scrollTo(tester, find.text(AppStrings.writeReview));
      expect(find.text('Minh Anh'), findsOneWidget);
      expect(find.text('42 ${AppStrings.reviewsCountSuffix}'), findsOneWidget);

      // Viết đánh giá khi chưa đăng nhập → màn đăng nhập.
      await tester.tap(find.text(AppStrings.writeReview));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueWithGoogle));
      await settle(tester);

      // Sau đăng nhập mở luôn form viết đánh giá.
      expect(find.text(AppStrings.reviewFormTitle), findsOneWidget);
      expect(find.text(AppStrings.tapToRate), findsOneWidget);
      await tester.tap(starInput(2));
      await tester.pump();
      expect(find.text(AppStrings.ratingLabels[1]), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Sân hơi tối');
      await tester.tap(find.text(AppStrings.send));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.reviewSaved), findsOneWidget);
      expect(find.text(AppStrings.yourReview.toUpperCase()), findsOneWidget);
      expect(find.text('Sân hơi tối'), findsOneWidget);
      expect(find.text('43 ${AppStrings.reviewsCountSuffix}'), findsOneWidget);
      expect(find.text(AppStrings.editReview), findsOneWidget);

      // Sửa: 2 → 5 sao, số lượt giữ nguyên.
      await tester.tap(find.text(AppStrings.editReview));
      await settle(tester);
      expect(find.text(AppStrings.save), findsOneWidget);
      await tester.tap(starInput(5));
      await tester.pump();
      await tester.tap(find.text(AppStrings.save));
      await settle(tester);
      expect(find.text('43 ${AppStrings.reviewsCountSuffix}'), findsOneWidget);
      expect(find.text(((4.8 * 42 + 5) / 43).toStringAsFixed(1)), findsWidgets);

      // Xóa (có hỏi lại).
      await tester.tap(find.text(AppStrings.editReview));
      await settle(tester);
      await tester.tap(find.text(AppStrings.deleteReview));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.deleteReviewConfirm), findsOneWidget);
      await tester.tap(find.text(AppStrings.delete));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.reviewDeleted), findsOneWidget);
      expect(find.text(AppStrings.yourReview.toUpperCase()), findsNothing);
      expect(find.text('42 ${AppStrings.reviewsCountSuffix}'), findsOneWidget);
      expect(find.text(AppStrings.writeReview), findsOneWidget);
    },
  );

  testWidgets('Đánh giá của tôi: liệt kê đánh giá đã viết', (tester) async {
    await openCourt(tester);
    await scrollTo(tester, find.text(AppStrings.writeReview));
    await tester.tap(find.text(AppStrings.writeReview));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.continueWithGoogle));
    await settle(tester);
    await tester.tap(starInput(4));
    await tester.pump(); // nút Gửi chỉ bật sau khi chọn sao
    await tester.tap(find.text(AppStrings.send));
    await settle(tester);

    // Sang tab Cá nhân → Đánh giá của tôi.
    appRouter.go('/profile');
    await settle(tester);
    await tester.tap(find.text(AppStrings.myReviews));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(courtName), findsOneWidget);
    expect(find.text(AppStrings.myReviewsEmptyTitle), findsNothing);
  });
}
