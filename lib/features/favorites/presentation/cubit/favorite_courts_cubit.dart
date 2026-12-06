import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';

enum FavoriteCourtsStatus { initial, loading, success, failure }

class FavoriteCourtsState extends Equatable {
  const FavoriteCourtsState({
    this.status = FavoriteCourtsStatus.initial,
    this.courts = const [],
  });

  final FavoriteCourtsStatus status;
  final List<Court> courts;

  @override
  List<Object?> get props => [status, courts];
}

/// Thông tin các sân trong danh sách yêu thích (màn "Yêu thích").
///
/// Giữ cache theo id: bỏ tim thì sân biến mất ngay, chỉ tải thêm sân mới lưu.
class FavoriteCourtsCubit extends Cubit<FavoriteCourtsState> {
  FavoriteCourtsCubit({required CourtRepository courtRepository})
    : _courts = courtRepository,
      super(const FavoriteCourtsState());

  final CourtRepository _courts;
  final Map<String, Court> _cache = {};

  /// Id đã tìm mà không có sân (sân bị xóa): không tải lại mãi.
  final Set<String> _missing = {};
  List<String> _ids = const [];

  Future<void> sync(List<String> ids, {bool force = false}) async {
    _ids = ids;
    if (force) {
      _cache.clear();
      _missing.clear();
    }
    final toLoad = [
      for (final id in ids)
        if (!_cache.containsKey(id) && !_missing.contains(id)) id,
    ];
    if (toLoad.isEmpty) {
      _emitFromCache(FavoriteCourtsStatus.success);
      return;
    }
    emit(
      FavoriteCourtsState(
        status: FavoriteCourtsStatus.loading,
        courts: _visible(),
      ),
    );
    try {
      final loaded = await _courts.getCourtsByIds(toLoad);
      for (final c in loaded) {
        _cache[c.id] = c;
      }
      _missing.addAll(toLoad.where((id) => !_cache.containsKey(id)));
      if (!isClosed) _emitFromCache(FavoriteCourtsStatus.success);
    } catch (e) {
      developer.log('Không tải được sân yêu thích: $e', name: 'Favorites');
      if (!isClosed) _emitFromCache(FavoriteCourtsStatus.failure);
    }
  }

  Future<void> retry() => sync(_ids, force: true);

  List<Court> _visible() => [for (final id in _ids) ?_cache[id]];

  void _emitFromCache(FavoriteCourtsStatus status) =>
      emit(FavoriteCourtsState(status: status, courts: _visible()));
}
