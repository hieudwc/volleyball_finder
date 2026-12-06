import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/app/app.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_card.dart';
import 'package:volleyball_finder/features/favorites/data/fake_favorites_repository.dart';
import 'package:volleyball_finder/features/favorites/domain/favorites_repository.dart';

/// Xóa chậm như Firestore thật (chờ server xác nhận).
class _SlowRemoveFavorites extends FakeFavoritesRepository {
  @override
  Future<void> removeFavorite(String uid, String courtId) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return super.removeFavorite(uid, courtId);
  }
}

/// Luồng Yêu thích trên toàn app với dữ liệu giả (không cần Firebase).
void main() {
  setUp(() async {
    await GetIt.instance.reset();
    setupDependencies(useFakeData: true);
  });

  Future<void> startApp(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const VolleyballFinderApp());
    // Router toàn cục giữ tab của test trước: luôn quay về tab Sân.
    await tester.tap(find.text(AppStrings.tabCourts).last);
    // Frame đầu mới dựng màn và bắt đầu tải (dữ liệu giả trễ 500ms);
    // pumpAndSettle không chờ timer nên phải pump thêm.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
  }

  // Icon tab "Yêu thích" cũng là trái tim: chỉ tìm trong card sân.
  Finder cardIcon(IconData icon) =>
      find.descendant(of: find.byType(CourtCard), matching: find.byIcon(icon));

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  testWidgets('chưa đăng nhập: tab Yêu thích mời đăng nhập', (tester) async {
    await startApp(tester);
    await openTab(tester, AppStrings.tabFavorites);
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.favoritesSignInTitle), findsOneWidget);
  });

  testWidgets(
    'bấm tim khi chưa đăng nhập → đăng nhập → sân được lưu; bỏ rồi hoàn tác',
    (tester) async {
      await startApp(tester);
      expect(cardIcon(AppIcons.heartFill), findsNothing);

      // Bấm tim ở card đầu tiên → mở màn đăng nhập.
      await tester.tap(cardIcon(AppIcons.heart).first);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.continueWithGoogle), findsOneWidget);

      await tester.tap(find.text(AppStrings.continueWithGoogle));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // Quay lại danh sách: tim đã đỏ, có thông báo đã lưu.
      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.addedToFavorites), findsOneWidget);
      expect(cardIcon(AppIcons.heartFill), findsOneWidget);

      // Tab Yêu thích có đúng 1 sân.
      await openTab(tester, AppStrings.tabFavorites);
      expect(find.text('1 ${AppStrings.savedCourtsSummary}'), findsOneWidget);
      expect(find.text('Nhà thi đấu Cầu Giấy'), findsOneWidget);

      // Bỏ tim → danh sách trống, có nút Hoàn tác.
      await tester.tap(cardIcon(AppIcons.heartFill));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.favoritesEmptyTitle), findsOneWidget);
      expect(find.text(AppStrings.undo), findsOneWidget);

      await tester.tap(find.text(AppStrings.undo));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Nhà thi đấu Cầu Giấy'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'bỏ sân cuối khi server trả lời chậm: không lỗi, Hoàn tác vẫn chạy',
    (tester) async {
      GetIt.instance
        ..allowReassignment = true
        ..registerSingleton<FavoritesRepository>(_SlowRemoveFavorites());
      await startApp(tester);

      await tester.tap(cardIcon(AppIcons.heart).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueWithGoogle));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      await openTab(tester, AppStrings.tabFavorites);
      await tester.tap(cardIcon(AppIcons.heartFill));
      // Thông báo hiện trước khi server trả lời (server chậm 1s); chờ thông
      // báo "đã lưu" trước đó trượt xuống xong.
      // Pump từng bước nhỏ để thông báo cũ chạy hết animation trượt xuống
      // (khoảng 350ms), vẫn trước khi server trả lời (1s).
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text(AppStrings.undo), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.favoritesEmptyTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.undo));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Nhà thi đấu Cầu Giấy'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
