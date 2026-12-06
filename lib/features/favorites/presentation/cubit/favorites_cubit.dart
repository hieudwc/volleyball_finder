import 'dart:async';
import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/favorites/domain/favorites_repository.dart';

enum FavoritesStatus { signedOut, loading, ready, failure }

/// Kết quả khi bấm nút tim.
enum FavoriteToggleResult { added, removed, needsSignIn, failed }

class FavoritesState extends Equatable {
  const FavoritesState({
    this.status = FavoritesStatus.signedOut,
    this.uid,
    this.ids = const [],
  });

  final FavoritesStatus status;
  final String? uid;

  /// Id sân yêu thích, mới thêm đứng trước.
  final List<String> ids;

  bool get isSignedIn => uid != null;
  bool isFavorite(String courtId) => ids.contains(courtId);

  @override
  List<Object?> get props => [status, uid, ids];
}

/// Danh sách id sân yêu thích của người đang đăng nhập (đặt ở gốc app để
/// nút tim ở mọi màn hình cùng một trạng thái).
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required AuthRepository authRepository,
    required FavoritesRepository favoritesRepository,
  }) : _auth = authRepository,
       _favorites = favoritesRepository,
       super(const FavoritesState());

  final AuthRepository _auth;
  final FavoritesRepository _favorites;
  StreamSubscription<String?>? _authSub;
  StreamSubscription<List<String>>? _idsSub;

  void start() {
    _authSub ??= _auth
        .authStateChanges()
        .map((u) => u?.uid)
        .distinct()
        .listen(_onUid);
  }

  void _onUid(String? uid) {
    unawaited(_idsSub?.cancel());
    _idsSub = null;
    if (isClosed) return;
    if (uid == null) {
      emit(const FavoritesState());
      return;
    }
    emit(FavoritesState(status: FavoritesStatus.loading, uid: uid));
    _idsSub = _favorites
        .watchFavoriteIds(uid)
        .listen(
          (ids) {
            if (!isClosed && state.uid == uid) {
              emit(
                FavoritesState(
                  status: FavoritesStatus.ready,
                  uid: uid,
                  ids: ids,
                ),
              );
            }
          },
          onError: (Object e) {
            developer.log('Không tải được yêu thích: $e', name: 'Favorites');
            if (!isClosed && state.uid == uid) {
              emit(
                FavoritesState(
                  status: FavoritesStatus.failure,
                  uid: uid,
                  ids: state.ids,
                ),
              );
            }
          },
        );
  }

  /// Thêm/bỏ [courtId]. Giao diện đổi ngay; nếu ghi lỗi thì trả lại như cũ.
  Future<FavoriteToggleResult> toggle(String courtId) async {
    // Đọc uid trực tiếp từ Auth: vừa đăng nhập xong thì state có thể chưa kịp
    // cập nhật.
    final uid = _auth.currentUser?.uid;
    if (uid == null) return FavoriteToggleResult.needsSignIn;

    final before = state;
    final adding = !before.isFavorite(courtId);
    emit(
      FavoritesState(
        status: before.status,
        uid: uid,
        ids: adding
            ? [courtId, ...before.ids]
            : [
                for (final id in before.ids)
                  if (id != courtId) id,
              ],
      ),
    );
    try {
      if (adding) {
        await _favorites.addFavorite(uid, courtId);
      } else {
        await _favorites.removeFavorite(uid, courtId);
      }
      return adding ? FavoriteToggleResult.added : FavoriteToggleResult.removed;
    } catch (e) {
      developer.log('Không cập nhật được yêu thích: $e', name: 'Favorites');
      if (!isClosed && state.uid == uid) {
        final now = state.ids;
        emit(
          FavoritesState(
            status: state.status,
            uid: uid,
            ids: adding
                ? [
                    for (final id in now)
                      if (id != courtId) id,
                  ]
                : (now.contains(courtId) ? now : [courtId, ...now]),
          ),
        );
      }
      return FavoriteToggleResult.failed;
    }
  }

  @override
  Future<void> close() async {
    await _authSub?.cancel();
    await _idsSub?.cancel();
    return super.close();
  }
}
