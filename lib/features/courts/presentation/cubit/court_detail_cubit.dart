import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';
import 'package:volleyball_finder/features/courts/presentation/cubit/court_detail_state.dart';

/// Quản lý trạng thái tải thông tin chi tiết một sân bóng chuyền.
class CourtDetailCubit extends Cubit<CourtDetailState> {
  CourtDetailCubit({required CourtRepository courtRepository})
    : _courtRepository = courtRepository,
      super(const CourtDetailState());

  final CourtRepository _courtRepository;

  Future<void> loadCourt(String courtId) async {
    emit(
      state.copyWith(
        status: CourtDetailStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final court = await _courtRepository.getCourtById(courtId);
      if (court == null) {
        emit(
          state.copyWith(
            status: CourtDetailStatus.failure,
            errorMessage: AppStrings.courtNotFound,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: CourtDetailStatus.success,
          court: court,
          clearErrorMessage: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CourtDetailStatus.failure,
          errorMessage: AppStrings.loadCourtDetailError,
        ),
      );
    }
  }

  /// Cập nhật điểm sau khi người dùng viết/sửa/xóa đánh giá (không tải lại).
  void updateRating({required double ratingAvg, required int ratingCount}) {
    final court = state.court;
    if (court == null) return;
    emit(
      state.copyWith(
        court: court.withRating(ratingAvg: ratingAvg, ratingCount: ratingCount),
      ),
    );
  }
}
