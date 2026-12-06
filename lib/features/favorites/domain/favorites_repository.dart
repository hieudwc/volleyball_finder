/// Sân yêu thích của người dùng (`users/{uid}/favorites/{courtId}`).
abstract interface class FavoritesRepository {
  /// Id các sân yêu thích của [uid], mới thêm đứng trước. Phát lại mỗi khi
  /// danh sách thay đổi.
  Stream<List<String>> watchFavoriteIds(String uid);

  Future<void> addFavorite(String uid, String courtId);

  Future<void> removeFavorite(String uid, String courtId);
}
