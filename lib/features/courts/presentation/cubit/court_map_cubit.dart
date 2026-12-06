import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_map_state.dart';

/// Quản lý dữ liệu cho màn Bản đồ: danh sách sân và vị trí người dùng.
class CourtMapCubit extends Cubit<CourtMapState> {
  CourtMapCubit({
    required CourtRepository courtRepository,
    required LocationService locationService,
  }) : _courtRepository = courtRepository,
       _locationService = locationService,
       super(const CourtMapState());

  final CourtRepository _courtRepository;
  final LocationService _locationService;

  /// Tải sân và lấy vị trí (không báo lỗi định vị khi mở màn hình).
  Future<void> initialize() async {
    await Future.wait([loadCourts(), _refreshLocationSilently()]);
  }

  Future<void> loadCourts() async {
    emit(
      state.copyWith(status: CourtMapStatus.loading, clearErrorMessage: true),
    );
    try {
      final courts = await _courtRepository.getCourts();
      if (isClosed) return;
      emit(state.copyWith(status: CourtMapStatus.success, courts: courts));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CourtMapStatus.failure,
          errorMessage: AppStrings.loadCourtsError,
        ),
      );
    }
  }

  /// Lọc theo từ khóa (không dấu) trên danh sách đã tải.
  void searchChanged(String query) {
    if (query == state.filter.query) return;
    emit(state.copyWith(filter: state.filter.copyWith(query: query)));
  }

  /// Lọc theo loại sân; `null` để hiện tất cả.
  void filterByType(CourtType? type) {
    if (type == state.filter.type) return;
    emit(
      state.copyWith(
        filter: type == null
            ? state.filter.copyWith(clearType: true)
            : state.filter.copyWith(type: type),
      ),
    );
  }

  /// Ẩn banner lỗi định vị.
  void dismissLocationFailure() {
    if (state.locationFailure == null) return;
    emit(state.copyWith(clearLocationFailure: true));
  }

  /// Lấy vị trí hiện tại theo yêu cầu người dùng (nút "Vị trí của tôi").
  ///
  /// Trả về vị trí để UI di chuyển bản đồ; `null` nếu thất bại (khi đó
  /// [CourtMapState.locationFailure] được đặt để UI giải thích).
  Future<GeoPointData?> locateMe() async {
    if (state.isLocating) return null;
    emit(state.copyWith(isLocating: true, clearLocationFailure: true));
    try {
      final location = await _locationService.getCurrentLocation();
      if (isClosed) return null;
      emit(state.copyWith(userLocation: location, isLocating: false));
      return location;
    } on LocationException catch (e) {
      if (isClosed) return null;
      emit(state.copyWith(isLocating: false, locationFailure: e.failure));
      return null;
    }
  }

  Future<void> _refreshLocationSilently() async {
    try {
      final location = await _locationService.getCurrentLocation();
      if (isClosed) return;
      emit(state.copyWith(userLocation: location));
    } on LocationException {
      // Không làm phiền người dùng khi mở màn hình.
    }
  }
}
