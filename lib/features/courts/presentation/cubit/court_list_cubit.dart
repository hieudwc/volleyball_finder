import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_state.dart';

/// Quản lý trạng thái tải, tìm kiếm và lọc danh sách sân bóng chuyền.
///
/// - Debounce 400ms cho ô tìm kiếm: hủy timer cũ mỗi lần gõ.
/// - Request-id guard: chỉ emit kết quả nếu request vẫn là mới nhất.
/// - Nút xóa (X) và clearFilters tải lại ngay (không debounce).
class CourtListCubit extends Cubit<CourtListState> {
  CourtListCubit({required CourtRepository courtRepository})
      : _courtRepository = courtRepository,
        super(const CourtListState());

  final CourtRepository _courtRepository;

  Timer? _debounceTimer;
  int _latestRequestId = 0;

  static const _debounceDuration = Duration(milliseconds: 400);

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Tải danh sách sân theo bộ lọc hiện tại (ngay lập tức, không debounce).
  Future<void> loadCourts() async {
    _debounceTimer?.cancel();
    await _fetchCourts();
  }

  /// Cập nhật từ khóa tìm kiếm với debounce 400ms.
  void searchChanged(String query) {
    if (query == state.filter.query) return;
    emit(state.copyWith(filter: state.filter.copyWith(query: query)));

    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, _fetchCourts);
  }

  /// Xóa từ khóa tìm kiếm và tải lại ngay (không debounce).
  Future<void> clearSearch() async {
    if (state.filter.query.isEmpty) return;
    _debounceTimer?.cancel();
    emit(state.copyWith(filter: state.filter.copyWith(query: '')));
    await _fetchCourts();
  }

  /// Cập nhật bộ lọc loại sân và tải lại ngay.
  Future<void> filterByType(CourtType? type) async {
    if (type == state.filter.type) return;
    final nextFilter = type == null
        ? state.filter.copyWith(clearType: true)
        : state.filter.copyWith(type: type);
    emit(state.copyWith(filter: nextFilter));
    await loadCourts();
  }

  /// Đặt lại toàn bộ bộ lọc và tải lại ngay (không debounce).
  Future<void> clearFilters() async {
    if (!state.filter.hasActiveFilter) return;
    _debounceTimer?.cancel();
    emit(state.copyWith(filter: const CourtFilter()));
    await _fetchCourts();
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }

  // ---------------------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------------------

  Future<void> _fetchCourts() async {
    _latestRequestId++;
    final requestId = _latestRequestId;
    final filterSnapshot = state.filter;

    emit(
      state.copyWith(
        status: CourtListStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final courts = await _courtRepository.getCourts(filter: filterSnapshot);
      if (requestId != _latestRequestId) return; // kết quả cũ, bỏ qua
      emit(
        state.copyWith(
          status: CourtListStatus.success,
          courts: courts,
          clearErrorMessage: true,
        ),
      );
    } catch (_) {
      if (requestId != _latestRequestId) return;
      emit(
        state.copyWith(
          status: CourtListStatus.failure,
          errorMessage: AppStrings.loadCourtsError,
        ),
      );
    }
  }
}
