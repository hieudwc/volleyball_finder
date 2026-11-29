import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_state.dart';

class MockCourtRepository extends Mock implements CourtRepository {}

class MockLocationService extends Mock implements LocationService {}

void main() {
  late MockCourtRepository mockRepository;
  late MockLocationService mockLocationService;

  final baseDate = DateTime(2026, 1, 1);
  final indoorCourt = Court(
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
    amenities: const [CourtAmenity.lights, CourtAmenity.parking],
    ratingAvg: 4.8,
    ratingCount: 42,
    createdAt: baseDate,
    updatedAt: baseDate,
  );

  final beachCourt = Court(
    id: '2',
    name: 'Sân bóng chuyền bãi biển Mỹ Đình',
    address: 'Lê Đức Thọ',
    city: 'Hà Nội',
    district: 'Nam Từ Liêm',
    location: const GeoPointData(latitude: 21.0205, longitude: 105.7641),
    geohash: 'w7er07',
    type: CourtType.beach,
    surface: CourtSurface.sand,
    courtCount: 4,
    priceMin: 180000,
    priceMax: 260000,
    openHours: const {'mon': '06:00-22:00'},
    amenities: const [CourtAmenity.lights, CourtAmenity.shower],
    ratingAvg: 4.9,
    ratingCount: 51,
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

  group('CourtListCubit', () {
    test('trạng thái khởi tạo là initial với danh sách rỗng', () {
      final cubit = CourtListCubit(
        courtRepository: mockRepository,
        locationService: mockLocationService,
      );
      expect(cubit.state, const CourtListState());
      cubit.close();
    });

    blocTest<CourtListCubit, CourtListState>(
      'loadCourts phát ra [loading, success] khi tải thành công',
      build: () {
        when(
          () => mockRepository.getCourts(filter: any(named: 'filter')),
        ).thenAnswer((_) async => [indoorCourt, beachCourt]);
        return CourtListCubit(
          courtRepository: mockRepository,
          locationService: mockLocationService,
        );
      },
      act: (cubit) => cubit.loadCourts(),
      expect: () => [
        const CourtListState(status: CourtListStatus.loading),
        CourtListState(
          status: CourtListStatus.success,
          courts: [indoorCourt, beachCourt],
        ),
      ],
      verify: (_) {
        verify(
          () => mockRepository.getCourts(filter: const CourtFilter()),
        ).called(1);
      },
    );

    blocTest<CourtListCubit, CourtListState>(
      'loadCourts phát ra [loading, failure] khi repository ném lỗi',
      build: () {
        when(
          () => mockRepository.getCourts(filter: any(named: 'filter')),
        ).thenThrow(Exception('network error'));
        return CourtListCubit(
          courtRepository: mockRepository,
          locationService: mockLocationService,
        );
      },
      act: (cubit) => cubit.loadCourts(),
      expect: () => const [
        CourtListState(status: CourtListStatus.loading),
        CourtListState(
          status: CourtListStatus.failure,
          errorMessage: AppStrings.loadCourtsError,
        ),
      ],
    );

    blocTest<CourtListCubit, CourtListState>(
      'filterByType lọc theo loại sân và cho phép bỏ lọc về tất cả',
      build: () {
        when(
          () => mockRepository.getCourts(
            filter: const CourtFilter(type: CourtType.beach),
          ),
        ).thenAnswer((_) async => [beachCourt]);
        when(
          () => mockRepository.getCourts(filter: const CourtFilter()),
        ).thenAnswer((_) async => [indoorCourt, beachCourt]);
        return CourtListCubit(
          courtRepository: mockRepository,
          locationService: mockLocationService,
        );
      },
      act: (cubit) async {
        await cubit.filterByType(CourtType.beach);
        await cubit.filterByType(null);
      },
      expect: () => [
        const CourtListState(filter: CourtFilter(type: CourtType.beach)),
        const CourtListState(
          status: CourtListStatus.loading,
          filter: CourtFilter(type: CourtType.beach),
        ),
        CourtListState(
          status: CourtListStatus.success,
          courts: [beachCourt],
          filter: const CourtFilter(type: CourtType.beach),
        ),
        CourtListState(
          status: CourtListStatus.success,
          courts: [beachCourt],
          filter: const CourtFilter(),
        ),
        CourtListState(
          status: CourtListStatus.loading,
          courts: [beachCourt],
          filter: const CourtFilter(),
        ),
        CourtListState(
          status: CourtListStatus.success,
          courts: [indoorCourt, beachCourt],
          filter: const CourtFilter(),
        ),
      ],
    );

    // -------------------------------------------------------------------------
    // Debounce tests
    // -------------------------------------------------------------------------

    blocTest<CourtListCubit, CourtListState>(
      'searchChanged: gõ liên tiếp trong 400ms chỉ gọi getCourts 1 lần với '
      'từ khóa cuối cùng',
      build: () {
        when(
          () => mockRepository.getCourts(
            filter: const CourtFilter(query: 'mỹ đình'),
          ),
        ).thenAnswer((_) async => [beachCourt]);
        return CourtListCubit(
          courtRepository: mockRepository,
          locationService: mockLocationService,
        );
      },
      act: (cubit) async {
        // Gõ 3 lần liên tiếp không chờ debounce
        cubit.searchChanged('mỹ');
        cubit.searchChanged('mỹ đ');
        cubit.searchChanged('mỹ đình');
        // Chờ debounce 400ms kết thúc
        await Future<void>.delayed(const Duration(milliseconds: 450));
      },
      wait: const Duration(milliseconds: 500),
      expect: () => [
        // Mỗi lần gõ → emit filter mới
        const CourtListState(filter: CourtFilter(query: 'mỹ')),
        const CourtListState(filter: CourtFilter(query: 'mỹ đ')),
        const CourtListState(filter: CourtFilter(query: 'mỹ đình')),
        // Chỉ 1 lần loading + success với từ khóa cuối
        const CourtListState(
          status: CourtListStatus.loading,
          filter: CourtFilter(query: 'mỹ đình'),
        ),
        CourtListState(
          status: CourtListStatus.success,
          courts: [beachCourt],
          filter: const CourtFilter(query: 'mỹ đình'),
        ),
      ],
      verify: (_) {
        // getCourts chỉ được gọi đúng 1 lần với từ khóa cuối
        verify(
          () => mockRepository.getCourts(
            filter: const CourtFilter(query: 'mỹ đình'),
          ),
        ).called(1);
        verifyNever(
          () =>
              mockRepository.getCourts(filter: const CourtFilter(query: 'mỹ')),
        );
        verifyNever(
          () => mockRepository.getCourts(
            filter: const CourtFilter(query: 'mỹ đ'),
          ),
        );
      },
    );

    blocTest<CourtListCubit, CourtListState>(
      'clearSearch tải lại ngay (không debounce)',
      build: () {
        when(
          () => mockRepository.getCourts(filter: const CourtFilter()),
        ).thenAnswer((_) async => [indoorCourt, beachCourt]);
        return CourtListCubit(
          courtRepository: mockRepository,
          locationService: mockLocationService,
        )..emit(
          CourtListState(
            status: CourtListStatus.success,
            courts: [beachCourt],
            filter: const CourtFilter(query: 'mỹ đình'),
          ),
        );
      },
      act: (cubit) => cubit.clearSearch(),
      expect: () => [
        CourtListState(
          status: CourtListStatus.success,
          courts: [beachCourt],
          filter: const CourtFilter(),
        ),
        CourtListState(
          status: CourtListStatus.loading,
          courts: [beachCourt],
          filter: const CourtFilter(),
        ),
        CourtListState(
          status: CourtListStatus.success,
          courts: [indoorCourt, beachCourt],
          filter: const CourtFilter(),
        ),
      ],
    );
  });

  group('CourtListCubit - Gần tôi', () {
    // Đứng ngay cạnh sân cát Mỹ Đình, xa Cầu Giấy hơn.
    const userNearBeach = GeoPointData(latitude: 21.0200, longitude: 105.7640);

    CourtListCubit buildCubit() => CourtListCubit(
      courtRepository: mockRepository,
      locationService: mockLocationService,
    );

    CourtListState loadedState() => CourtListState(
      status: CourtListStatus.success,
      courts: [indoorCourt, beachCourt],
    );

    blocTest<CourtListCubit, CourtListState>(
      'bật Gần tôi: lấy vị trí rồi sắp xếp sân gần nhất lên đầu',
      build: () {
        when(
          () => mockLocationService.getCurrentLocation(),
        ).thenAnswer((_) async => userNearBeach);
        return buildCubit();
      },
      seed: loadedState,
      act: (cubit) => cubit.toggleNearMe(),
      expect: () => [
        loadedState().copyWith(isLocating: true),
        loadedState().copyWith(
          userLocation: userNearBeach,
          sortByDistance: true,
          isLocating: false,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.visibleCourts, [beachCourt, indoorCourt]);
        // Thứ tự gốc từ repository không bị thay đổi.
        expect(cubit.state.courts, [indoorCourt, beachCourt]);
        expect(cubit.state.distanceTo(beachCourt), lessThan(100));
      },
    );

    blocTest<CourtListCubit, CourtListState>(
      'bật Gần tôi khi bị từ chối quyền: báo lỗi và không sắp xếp',
      build: () {
        when(
          () => mockLocationService.getCurrentLocation(),
        ).thenThrow(const LocationException(LocationFailure.permissionDenied));
        return buildCubit();
      },
      seed: loadedState,
      act: (cubit) => cubit.toggleNearMe(),
      expect: () => [
        loadedState().copyWith(isLocating: true),
        loadedState().copyWith(
          isLocating: false,
          locationFailure: LocationFailure.permissionDenied,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.sortByDistance, isFalse);
        expect(cubit.state.visibleCourts, [indoorCourt, beachCourt]);
      },
    );

    blocTest<CourtListCubit, CourtListState>(
      'bấm lần 2 thì tắt Gần tôi, không lấy lại vị trí',
      build: buildCubit,
      seed: () => loadedState().copyWith(
        userLocation: userNearBeach,
        sortByDistance: true,
      ),
      act: (cubit) => cubit.toggleNearMe(),
      expect: () => [
        loadedState().copyWith(
          userLocation: userNearBeach,
          sortByDistance: false,
        ),
      ],
      verify: (_) {
        verifyNever(() => mockLocationService.getCurrentLocation());
      },
    );

    blocTest<CourtListCubit, CourtListState>(
      'initialize: lỗi định vị khi mở màn hình được bỏ qua, vẫn tải sân',
      build: () {
        when(
          () => mockRepository.getCourts(filter: any(named: 'filter')),
        ).thenAnswer((_) async => [indoorCourt, beachCourt]);
        when(() => mockLocationService.getCurrentLocation()).thenThrow(
          const LocationException(LocationFailure.permissionDeniedForever),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.initialize(),
      verify: (cubit) {
        expect(cubit.state.status, CourtListStatus.success);
        expect(cubit.state.courts, [indoorCourt, beachCourt]);
        expect(cubit.state.locationFailure, isNull);
        expect(cubit.state.userLocation, isNull);
      },
    );
  });
}
