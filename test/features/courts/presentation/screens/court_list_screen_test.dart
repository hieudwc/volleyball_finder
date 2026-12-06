import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:volleyball_finder/app/theme.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_list_screen.dart';

import '../../../../helpers/favorites_provider.dart';

class MockLocationService extends Mock implements LocationService {}

void main() {
  final getIt = GetIt.instance;

  setUp(() {
    final location = MockLocationService();
    when(
      () => location.getCurrentLocation(),
    ).thenThrow(const LocationException(LocationFailure.permissionDenied));
    getIt
      ..allowReassignment = true
      ..registerSingleton<CourtRepository>(
        FakeCourtRepository(simulatedDelay: Duration.zero),
      )
      ..registerSingleton<LocationService>(location);
  });

  tearDown(() => getIt.reset());

  testWidgets('màn 360×740: hiện tiêu đề, chip lọc, card sân, không tràn', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      withFavorites(
        MaterialApp(theme: AppTheme.light, home: const CourtListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.courtListTitle), findsOneWidget);
    expect(find.text(AppStrings.filterNearMe), findsOneWidget);
    expect(find.text('Nhà thi đấu Cầu Giấy'), findsOneWidget);
    expect(find.textContaining('10 ${AppStrings.courtUnit}'), findsOneWidget);
  });

  testWidgets('tìm không ra kết quả: hiện trạng thái rỗng, không lỗi layout', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      withFavorites(
        MaterialApp(theme: AppTheme.light, home: const CourtListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'caa');
    // Chờ hết debounce 400ms rồi để danh sách tải lại.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.emptyCourtsTitle), findsOneWidget);
    expect(find.text(AppStrings.resetFilter), findsOneWidget);

    // Bấm "Xóa bộ lọc" thì danh sách quay lại.
    await tester.tap(find.text(AppStrings.resetFilter));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Nhà thi đấu Cầu Giấy'), findsOneWidget);
  });

  testWidgets('tải lỗi khi chưa có dữ liệu: hiện màn lỗi, không lỗi layout', (
    tester,
  ) async {
    getIt.registerSingleton<CourtRepository>(_FailingRepository());

    await tester.pumpWidget(
      withFavorites(
        MaterialApp(theme: AppTheme.light, home: const CourtListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.loadCourtsError), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
  });
}

class _FailingRepository implements CourtRepository {
  @override
  Future<List<Court>> getCourts({CourtFilter filter = const CourtFilter()}) =>
      Future.error(Exception('offline'));

  @override
  Future<Court?> getCourtById(String id) async => null;

  @override
  Future<List<Court>> getCourtsByIds(List<String> ids) async => const [];
}
