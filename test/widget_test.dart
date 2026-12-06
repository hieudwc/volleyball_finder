import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/app/app.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';

void main() {
  setUpAll(() {
    setupDependencies(useFakeData: true);
  });

  testWidgets('Hiển thị màn hình danh sách sân và bottom navigation 5 tab', (
    tester,
  ) async {
    await tester.pumpWidget(const VolleyballFinderApp());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text(AppStrings.courtListTitle), findsOneWidget);
    expect(find.text(AppStrings.tabCourts), findsOneWidget);
    expect(find.text(AppStrings.tabMap), findsOneWidget);
    expect(find.text(AppStrings.tabMatches), findsOneWidget);
    expect(find.text(AppStrings.tabFavorites), findsOneWidget);
    expect(find.text(AppStrings.tabProfile), findsOneWidget);
  });
}
