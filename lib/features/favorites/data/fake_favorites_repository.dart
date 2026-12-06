import 'dart:async';

import 'package:volleyball_finder/features/favorites/domain/favorites_repository.dart';

/// Yêu thích lưu trong bộ nhớ, dùng khi chạy `USE_FAKE_DATA` và trong test.
class FakeFavoritesRepository implements FavoritesRepository {
  final Map<String, List<String>> _byUser = {};
  final StreamController<String> _changes = StreamController.broadcast();

  List<String> _ids(String uid) => List.unmodifiable(_byUser[uid] ?? const []);

  @override
  Stream<List<String>> watchFavoriteIds(String uid) {
    // Đăng ký nghe thay đổi cùng lúc với phát giá trị đầu, không để hở
    // khoảng nào làm lỡ một lần thêm/bỏ (async* + yield* có khe hở đó).
    StreamSubscription<String>? sub;
    late final StreamController<List<String>> out;
    out = StreamController<List<String>>(
      onListen: () {
        sub = _changes.stream
            .where((u) => u == uid)
            .listen((_) => out.add(_ids(uid)));
        out.add(_ids(uid));
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Future<void> addFavorite(String uid, String courtId) async {
    final ids = _byUser.putIfAbsent(uid, () => []);
    if (ids.contains(courtId)) return;
    ids.insert(0, courtId);
    _changes.add(uid);
  }

  @override
  Future<void> removeFavorite(String uid, String courtId) async {
    if (_byUser[uid]?.remove(courtId) ?? false) _changes.add(uid);
  }
}
