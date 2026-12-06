import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/app/theme.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/screens/court_detail_screen.dart';
import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/reviews/data/fake_review_repository.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';

import '../../../../helpers/favorites_provider.dart';

class MockCourtRepository extends Mock implements CourtRepository {}

void main() {
  late MockCourtRepository mockRepository;

  final baseDate = DateTime(2026, 1, 1);

  final courtWithZalo = Court(
    id: 'court-zalo',
    name: 'Sân bóng chuyền bãi biển Mỹ Đình',
    address: 'Đường Lê Đức Thọ, Mỹ Đình 1',
    city: 'Hà Nội',
    district: 'Nam Từ Liêm',
    location: const GeoPointData(latitude: 21.0205, longitude: 105.7641),
    geohash: 'w7er07',
    type: CourtType.beach,
    surface: CourtSurface.sand,
    courtCount: 4,
    priceMin: 180000,
    priceMax: 260000,
    openHours: const {'mon': '06:00-22:00', 'sat': '06:00-23:00'},
    amenities: const [CourtAmenity.lights, CourtAmenity.shower],
    phone: '0978123456',
    zalo: '0978123456',
    ratingAvg: 4.9,
    ratingCount: 51,
    createdAt: baseDate,
    updatedAt: baseDate,
  );

  final courtNoZalo = Court(
    id: 'court-no-zalo',
    name: 'Nhà thi đấu Cầu Giấy',
    address: '35 Trần Quý Kiên',
    city: 'Hà Nội',
    district: 'Cầu Giấy',
    location: const GeoPointData(latitude: 21.0369, longitude: 105.7905),
    geohash: 'w7er0z',
    type: CourtType.indoor,
    surface: CourtSurface.wood,
    courtCount: 3,
    priceMin: 200000,
    priceMax: 300000,
    openHours: const {'mon': '06:00-22:00'},
    amenities: const [CourtAmenity.lights],
    phone: '02437912345',
    ratingAvg: 4.8,
    ratingCount: 42,
    createdAt: baseDate,
    updatedAt: baseDate,
  );

  setUpAll(() {
    registerFallbackValue(const CourtFilter());
  });

  setUp(() {
    mockRepository = MockCourtRepository();
    if (GetIt.instance.isRegistered<CourtRepository>()) {
      GetIt.instance.unregister<CourtRepository>();
    }
    GetIt.instance.registerLazySingleton<CourtRepository>(() => mockRepository);
    if (GetIt.instance.isRegistered<ReviewRepository>()) {
      GetIt.instance.unregister<ReviewRepository>();
    }
    GetIt.instance.registerLazySingleton<ReviewRepository>(
      () => FakeReviewRepository(
        courts: FakeCourtRepository(),
        delay: Duration.zero,
        seedSamples: false,
      ),
    );
  });

  tearDown(() {
    if (GetIt.instance.isRegistered<CourtRepository>()) {
      GetIt.instance.unregister<CourtRepository>();
    }
    if (GetIt.instance.isRegistered<ReviewRepository>()) {
      GetIt.instance.unregister<ReviewRepository>();
    }
  });

  // Chỉ dùng setSurfaceSize — không double-wrap MediaQuery
  Widget buildTestApp(String courtId) {
    return withFavorites(
      MaterialApp(
        theme: AppTheme.light,
        home: CourtDetailScreen(courtId: courtId),
      ),
    );
  }

  group('CourtDetailScreen – layout 360×740', () {
    testWidgets(
      'sân có zalo: không overflow, hiển thị đủ 3 nút (Chỉ đường, Gọi điện, Zalo)',
      (tester) async {
        when(
          () => mockRepository.getCourtById('court-zalo'),
        ).thenAnswer((_) async => courtWithZalo);

        // Đặt kích thước surface 360×740 (logical pixels)
        await tester.binding.setSurfaceSize(const Size(360, 740));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(buildTestApp('court-zalo'));
        await tester.pumpAndSettle();

        // Không có exception / overflow
        expect(tester.takeException(), isNull);

        // Đủ 3 nút
        expect(find.text(AppStrings.directionsGoogleMaps), findsOneWidget);
        expect(find.text(AppStrings.callOwner), findsOneWidget);
        expect(find.text(AppStrings.zalo), findsOneWidget);
      },
    );

    testWidgets(
      'sân không có zalo: chỉ 2 nút (Chỉ đường, Gọi điện), không có nút Zalo',
      (tester) async {
        when(
          () => mockRepository.getCourtById('court-no-zalo'),
        ).thenAnswer((_) async => courtNoZalo);

        await tester.binding.setSurfaceSize(const Size(360, 740));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(buildTestApp('court-no-zalo'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(AppStrings.directionsGoogleMaps), findsOneWidget);
        expect(find.text(AppStrings.callOwner), findsOneWidget);
        expect(find.text(AppStrings.zalo), findsNothing);
      },
    );
  });
}
