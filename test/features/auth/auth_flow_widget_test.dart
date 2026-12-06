import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/app/app.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';

/// Luồng đăng nhập trên toàn app với dữ liệu giả (không cần Firebase).
void main() {
  setUp(() async {
    await GetIt.instance.reset();
    setupDependencies(useFakeData: true);
  });

  Future<void> openProfileTab(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const VolleyballFinderApp());
    await tester.pump(const Duration(milliseconds: 600));
    // Nhãn trên thanh tab (router toàn cục có thể đang ở sẵn tab Cá nhân,
    // khi đó tiêu đề lớn cũng là "Cá nhân").
    await tester.tap(find.text(AppStrings.tabProfile).last);
    await tester.pumpAndSettle();
  }

  testWidgets('chưa đăng nhập: tab Cá nhân mời đăng nhập', (tester) async {
    await openProfileTab(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.signInToContinueTitle), findsOneWidget);
    expect(find.text(AppStrings.signIn), findsOneWidget);
  });

  testWidgets('đăng nhập Google (giả) rồi đăng xuất', (tester) async {
    await openProfileTab(tester);
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.continueWithGoogle), findsOneWidget);

    await tester.tap(find.text(AppStrings.continueWithGoogle));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Người dùng demo'), findsOneWidget);
    expect(find.text(AppStrings.signOut), findsOneWidget);

    // Kéo danh sách hồ sơ lên để nút Đăng xuất không bị thanh tab che.
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.signOut));
    await tester.pumpAndSettle();
    // Hộp thoại xác nhận: bấm nút Đăng xuất trong hộp thoại.
    await tester.tap(find.text(AppStrings.signOut).last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.signInToContinueTitle), findsOneWidget);
  });

  testWidgets('đăng ký email: kiểm tra dữ liệu nhập rồi tạo tài khoản', (
    tester,
  ) async {
    await openProfileTab(tester);
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.continueWithEmail));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.register).first);
    await tester.pumpAndSettle();

    // Bấm tạo tài khoản khi chưa nhập gì → báo thiếu tên.
    await tester.tap(
      find.widgetWithText(GestureDetector, AppStrings.register).last,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.emptyNameInput), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Đức Hiếu');
    await tester.enterText(fields.at(1), 'hieu@example.com');
    await tester.enterText(fields.at(2), '123');
    await tester.tap(
      find.widgetWithText(GestureDetector, AppStrings.register).last,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.shortPasswordInput), findsOneWidget);

    await tester.enterText(fields.at(2), '123456');
    await tester.tap(
      find.widgetWithText(GestureDetector, AppStrings.register).last,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Đức Hiếu'), findsOneWidget);
  });
}
