import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_detail_cubit.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_detail_state.dart';

class MockCourtRepository extends Mock implements CourtRepository {}

void main() {
  late MockCourtRepository mockRepository;

  final baseDate = DateTime(2026, 1, 1);
  final sampleCourt = Court(
    id: 'court-01',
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
  });

  group('CourtDetailCubit', () {
    test('trạng thái khởi tạo là initial', () {
      final cubit = CourtDetailCubit(courtRepository: mockRepository);
      expect(cubit.state, const CourtDetailState());
      cubit.close();
    });

    blocTest<CourtDetailCubit, CourtDetailState>(
      'loadCourt phát ra [loading, success] khi tải thành công',
      build: () {
        when(
          () => mockRepository.getCourtById('court-01'),
        ).thenAnswer((_) async => sampleCourt);
        return CourtDetailCubit(courtRepository: mockRepository);
      },
      act: (cubit) => cubit.loadCourt('court-01'),
      expect: () => [
        const CourtDetailState(status: CourtDetailStatus.loading),
        CourtDetailState(
          status: CourtDetailStatus.success,
          court: sampleCourt,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.getCourtById('court-01')).called(1);
      },
    );

    blocTest<CourtDetailCubit, CourtDetailState>(
      'loadCourt phát ra [loading, failure] khi repository trả null (không tìm thấy)',
      build: () {
        when(
          () => mockRepository.getCourtById('unknown-id'),
        ).thenAnswer((_) async => null);
        return CourtDetailCubit(courtRepository: mockRepository);
      },
      act: (cubit) => cubit.loadCourt('unknown-id'),
      expect: () => const [
        CourtDetailState(status: CourtDetailStatus.loading),
        CourtDetailState(
          status: CourtDetailStatus.failure,
          errorMessage: AppStrings.courtNotFound,
        ),
      ],
    );

    blocTest<CourtDetailCubit, CourtDetailState>(
      'loadCourt phát ra [loading, failure] khi repository ném lỗi',
      build: () {
        when(
          () => mockRepository.getCourtById(any()),
        ).thenThrow(Exception('network error'));
        return CourtDetailCubit(courtRepository: mockRepository);
      },
      act: (cubit) => cubit.loadCourt('court-01'),
      expect: () => const [
        CourtDetailState(status: CourtDetailStatus.loading),
        CourtDetailState(
          status: CourtDetailStatus.failure,
          errorMessage: AppStrings.loadCourtDetailError,
        ),
      ],
    );
  });
}
