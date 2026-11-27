import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_list_state.dart';

/// Quản lý trạng thái tải, tìm kiếm và lọc danh sách sân bóng chuyền.
class CourtListCubit extends Cubit<CourtListState> {
  CourtListCubit({required CourtRepository courtRepository})
      : _courtRepository = courtRepository,
        super(const CourtListState());

  final CourtRepository _courtRepository;

  /// Tải danh sách sân theo bộ lọc hiện tại.
  Future<void> loadCourts() async {
    emit(
      state.copyWith(
        status: CourtListStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final courts = await _courtRepository.getCourts(filter: state.filter);
      emit(
        state.copyWith(
          status: CourtListStatus.success,
          courts: courts,
          clearErrorMessage: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CourtListStatus.failure,
          errorMessage: AppStrings.loadCourtsError,
        ),
      );
    }
  }

  /// Cập nhật từ khóa tìm kiếm và tải lại danh sách sân.
  Future<void> searchChanged(String query) async {
    if (query == state.filter.query) return;
    emit(state.copyWith(filter: state.filter.copyWith(query: query)));
    await loadCourts();
  }

  /// Cập nhật bộ lọc loại sân (truyền `null` để bỏ lọc loại sân).
  Future<void> filterByType(CourtType? type) async {
    if (type == state.filter.type) return;
    final nextFilter = type == null
        ? state.filter.copyWith(clearType: true)
        : state.filter.copyWith(type: type);
    emit(state.copyWith(filter: nextFilter));
    await loadCourts();
  }

  /// Đặt lại toàn bộ bộ lọc tìm kiếm và tải lại danh sách.
  Future<void> clearFilters() async {
    if (!state.filter.hasActiveFilter) return;
    emit(state.copyWith(filter: const CourtFilter()));
    await loadCourts();
  }
}
