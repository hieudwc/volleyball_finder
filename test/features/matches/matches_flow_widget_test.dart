import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/app/app.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/app/router.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/matches/presentation/widgets/match_card.dart';

/// Luồng Tìm kèo trên toàn app với dữ liệu giả (không cần Firebase).
void main() {
  setUp(() async {
    await GetIt.instance.reset();
    setupDependencies(useFakeData: true);
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Future<void> openMatchesTab(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    appRouter.go('/matches');
    await tester.pumpWidget(const VolleyballFinderApp());
    await settle(tester);
  }

  Future<void> signInWithGoogle(WidgetTester tester) async {
    expect(find.text(AppStrings.continueWithGoogle), findsOneWidget);
    await tester.tap(find.text(AppStrings.continueWithGoogle));
    await settle(tester);
  }

  testWidgets('danh sách kèo mẫu → tham gia (đăng nhập trước) → rời kèo', (
    tester,
  ) async {
    await openMatchesTab(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(MatchCard), findsNWidgets(3));
    expect(find.text('Thiếu 2 người'), findsNWidgets(2));
    expect(find.text(AppStrings.matchFull), findsOneWidget);

    // Kèo bãi biển Mỹ Đình: cần 2, chưa ai tham gia.
    await tester.tap(find.text('Sân bóng chuyền bãi biển Mỹ Đình'));
    await settle(tester);
    expect(find.text(AppStrings.matchTitle), findsOneWidget);
    expect(find.text(AppStrings.noParticipants), findsOneWidget);

    await tester.tap(find.text(AppStrings.joinMatch));
    await tester.pumpAndSettle();
    await signInWithGoogle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.joinedMatch), findsOneWidget);
    expect(find.text('Người dùng demo (${AppStrings.you})'), findsOneWidget);
    expect(find.text('Thiếu 1 người'), findsOneWidget);
    expect(find.text(AppStrings.leaveMatch), findsOneWidget);

    await tester.tap(find.text(AppStrings.leaveMatch));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.leaveMatchConfirm), findsOneWidget);
    await tester.tap(find.text(AppStrings.leaveMatch).last);
    await settle(tester);
    expect(find.text(AppStrings.leftMatch), findsOneWidget);
    expect(find.text(AppStrings.joinMatch), findsOneWidget);
    expect(find.text(AppStrings.noParticipants), findsOneWidget);
  });

  testWidgets('đăng kèo mới → mở chi tiết → hiện trong "Kèo của tôi"', (
    tester,
  ) async {
    await openMatchesTab(tester);
    await tester.tap(find.text(AppStrings.createMatch));
    await tester.pumpAndSettle();
    await signInWithGoogle(tester);

    // Form đăng kèo: chưa chọn sân thì nút Đăng chưa bật.
    expect(find.text(AppStrings.chooseCourt), findsOneWidget);
    await tester.tap(find.text(AppStrings.chooseCourt));
    await settle(tester);
    await tester.tap(find.text('Nhà thi đấu Trịnh Hoài Đức'));
    await tester.pumpAndSettle();
    expect(find.text('Nhà thi đấu Trịnh Hoài Đức'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '45000');
    await tester.pump();
    await tester.tap(find.text(AppStrings.post));
    await settle(tester);

    // Tự mở chi tiết kèo vừa đăng; chủ kèo thấy nút Hủy kèo.
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.matchTitle), findsOneWidget);
    expect(find.text(AppStrings.cancelMatch), findsOneWidget);
    expect(find.text('45.000đ/người'), findsOneWidget);

    appRouter.pop();
    await settle(tester);
    await tester.tap(find.text(AppStrings.matchesMine));
    await settle(tester);
    expect(find.byType(MatchCard), findsOneWidget);
    expect(find.text(AppStrings.yourMatch), findsOneWidget);
  });
}
