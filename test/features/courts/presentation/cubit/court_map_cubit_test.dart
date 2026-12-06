import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_map_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_map_state.dart';

class MockCourtRepository extends Mock implements CourtRepository {}

class MockLocationService extends Mock implements LocationService {}

void main() {
  late MockCourtRepository mockRepository;
  late MockLocationService mockLocationService;

  const userLocation = GeoPointData(latitude: 21.0285, longitude: 105.8542);
  final baseDate = DateTime(2026, 1, 1);
  final court = Court(
    id: '1',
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
    createdAt: baseDate,
    updatedAt: baseDate,
  );

  setUpAll(() {
    registerFallbackValue(const CourtFilter());
  });

  setUp(() {
    mockRepository = MockCourtRepository();
    mockLocationService = MockLocationService();
  });

  CourtMapCubit buildCubit() => CourtMapCubit(
    courtRepository: mockRepository,
    locationService: mockLocationService,
  );

  group('CourtMapCubit', () {
    blocTest<CourtMapCubit, CourtMapState>(
      'initialize tải sân và lấy vị trí người dùng',
      build: () {
        when(
          () => mockRepository.getCourts(filter: any(named: 'filter')),
        ).thenAnswer((_) async => [court]);
        when(
          () => mockLocationService.getCurrentLocation(),
        ).thenAnswer((_) async => userLocation);
        return buildCubit();
      },
      act: (cubit) => cubit.initialize(),
      verify: (cubit) {
        expect(cubit.state.status, CourtMapStatus.success);
        expect(cubit.state.courts, [court]);
        expect(cubit.state.userLocation, userLocation);
        expect(cubit.state.distanceTo(court), closeTo(6680, 150));
      },
    );

    blocTest<CourtMapCubit, CourtMapState>(
      'initialize bỏ qua lỗi định vị, không báo lỗi',
      build: () {
        when(
          () => mockRepository.getCourts(filter: any(named: 'filter')),
        ).thenAnswer((_) async => [court]);
        when(
          () => mockLocationService.getCurrentLocation(),
        ).thenThrow(const LocationException(LocationFailure.serviceDisabled));
        return buildCubit();
      },
      act: (cubit) => cubit.initialize(),
      verify: (cubit) {
        expect(cubit.state.status, CourtMapStatus.success);
        expect(cubit.state.userLocation, isNull);
        expect(cubit.state.locationFailure, isNull);
      },
    );

    blocTest<CourtMapCubit, CourtMapState>(
      'loadCourts phát ra [loading, failure] khi repository ném lỗi',
      build: () {
        when(
          () => mockRepository.getCourts(filter: any(named: 'filter')),
        ).thenThrow(Exception('network error'));
        return buildCubit();
      },
      act: (cubit) => cubit.loadCourts(),
      expect: () => const [
        CourtMapState(status: CourtMapStatus.loading),
        CourtMapState(
          status: CourtMapStatus.failure,
          errorMessage: AppStrings.loadCourtsError,
        ),
      ],
    );

    test('locateMe trả về vị trí và lưu vào state', () async {
      when(
        () => mockLocationService.getCurrentLocation(),
      ).thenAnswer((_) async => userLocation);
      final cubit = buildCubit();

      final result = await cubit.locateMe();

      expect(result, userLocation);
      expect(cubit.state.userLocation, userLocation);
      expect(cubit.state.isLocating, isFalse);
      await cubit.close();
    });

    blocTest<CourtMapCubit, CourtMapState>(
      'locateMe khi bị từ chối vĩnh viễn: báo lỗi để UI mở Cài đặt',
      build: () {
        when(() => mockLocationService.getCurrentLocation()).thenThrow(
          const LocationException(LocationFailure.permissionDeniedForever),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.locateMe(),
      expect: () => const [
        CourtMapState(isLocating: true),
        CourtMapState(locationFailure: LocationFailure.permissionDeniedForever),
      ],
    );
  });

  group('CourtMapCubit - lọc trên bản đồ', () {
    final beach = Court(
      id: '2',
      name: 'Sân bóng chuyền bãi biển Mỹ Đình',
      address: 'Lê Đức Thọ',
      city: 'Hà Nội',
      district: 'Nam Từ Liêm',
      location: const GeoPointData(latitude: 21.0205, longitude: 105.7641),
      geohash: 'w7epwdxj6',
      type: CourtType.beach,
      surface: CourtSurface.sand,
      courtCount: 4,
      priceMin: 180000,
      priceMax: 260000,
      openHours: const {},
      amenities: const [],
      createdAt: baseDate,
      updatedAt: baseDate,
    );

    test('tìm không dấu và lọc loại sân, không gọi lại repository', () async {
      when(
        () => mockRepository.getCourts(filter: any(named: 'filter')),
      ).thenAnswer((_) async => [court, beach]);
      final cubit = buildCubit();
      await cubit.loadCourts();

      cubit.searchChanged('my dinh');
      expect(cubit.state.visibleCourts, [beach]);

      cubit.searchChanged('');
      cubit.filterByType(CourtType.indoor);
      expect(cubit.state.visibleCourts, [court]);

      cubit.filterByType(null);
      expect(cubit.state.visibleCourts, [court, beach]);
      verify(
        () => mockRepository.getCourts(filter: any(named: 'filter')),
      ).called(1);
      await cubit.close();
    });

    blocTest<CourtMapCubit, CourtMapState>(
      'dismissLocationFailure ẩn banner lỗi định vị',
      build: buildCubit,
      seed: () => const CourtMapState(
        locationFailure: LocationFailure.permissionDenied,
      ),
      act: (cubit) => cubit.dismissLocationFailure(),
      expect: () => const [CourtMapState()],
    );
  });
}
