import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/features/auth/data/fake_auth_repository.dart';
import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/favorites/data/fake_favorites_repository.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorite_courts_cubit.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorites_cubit.dart';

/// Ghi lên server luôn lỗi (mất mạng, bị rules chặn...).
class _FailingFavorites extends FakeFavoritesRepository {
  @override
  Future<void> addFavorite(String uid, String courtId) =>
      Future.error(Exception('offline'));
}

/// Đếm số lần gọi getCourtsByIds để kiểm tra cache.
class _CountingCourts extends FakeCourtRepository {
  _CountingCourts() : super(simulatedDelay: Duration.zero);
  final calls = <List<String>>[];

  @override
  Future<List<Court>> getCourtsByIds(List<String> ids) {
    calls.add(ids);
    return super.getCourtsByIds(ids);
  }
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  group('FavoritesCubit', () {
    late FakeAuthRepository auth;
    late FakeFavoritesRepository repo;
    late FavoritesCubit cubit;

    void build([FakeFavoritesRepository? r]) {
      repo = r ?? FakeFavoritesRepository();
      cubit = FavoritesCubit(authRepository: auth, favoritesRepository: repo)
        ..start();
    }

    setUp(() => auth = FakeAuthRepository(delay: Duration.zero));
    tearDown(() => cubit.close());

    test('chưa đăng nhập: bấm tim thì cần đăng nhập', () async {
      build();
      await settle();
      expect(cubit.state.isSignedIn, isFalse);
      expect(
        await cubit.toggle('court-hn-01'),
        FavoriteToggleResult.needsSignIn,
      );
      expect(cubit.state.ids, isEmpty);
    });

    test('đăng nhập: thêm rồi bỏ, mới thêm đứng trước', () async {
      build();
      await auth.signInWithGoogle();
      await settle();
      expect(cubit.state.status, FavoritesStatus.ready);

      expect(await cubit.toggle('a'), FavoriteToggleResult.added);
      expect(await cubit.toggle('b'), FavoriteToggleResult.added);
      await settle();
      expect(cubit.state.ids, ['b', 'a']);
      expect(cubit.state.isFavorite('a'), isTrue);

      expect(await cubit.toggle('a'), FavoriteToggleResult.removed);
      await settle();
      expect(cubit.state.ids, ['b']);
    });

    test('ghi lỗi: trả lại trạng thái cũ', () async {
      build(_FailingFavorites());
      await auth.signInWithGoogle();
      await settle();

      final result = await cubit.toggle('a');
      expect(result, FavoriteToggleResult.failed);
      expect(cubit.state.isFavorite('a'), isFalse);
    });

    test('đăng xuất thì xóa danh sách, đăng nhập lại thì tải lại', () async {
      build();
      await auth.signInWithGoogle();
      await settle();
      await cubit.toggle('a');
      await settle();

      await auth.signOut();
      await settle();
      expect(cubit.state, const FavoritesState());

      await auth.signInWithGoogle();
      await settle();
      expect(cubit.state.ids, ['a']);
    });
  });

  group('FavoriteCourtsCubit', () {
    test('tải đúng thứ tự, bỏ qua sân không còn tồn tại', () async {
      final courts = _CountingCourts();
      final cubit = FavoriteCourtsCubit(courtRepository: courts);
      await cubit.sync(['court-hn-02', 'khong-ton-tai', 'court-hn-01']);

      expect(cubit.state.status, FavoriteCourtsStatus.success);
      expect(cubit.state.courts.map((c) => c.id), [
        'court-hn-02',
        'court-hn-01',
      ]);
      await cubit.close();
    });

    test('bỏ tim: ẩn ngay, không tải lại; chỉ tải sân mới lưu', () async {
      final courts = _CountingCourts();
      final cubit = FavoriteCourtsCubit(courtRepository: courts);
      await cubit.sync(['court-hn-01', 'court-hn-02']);
      await cubit.sync(['court-hn-02']);
      expect(cubit.state.courts.map((c) => c.id), ['court-hn-02']);
      expect(courts.calls, hasLength(1));

      await cubit.sync(['court-hn-03', 'court-hn-02']);
      expect(courts.calls.last, ['court-hn-03']);
      expect(cubit.state.courts.first.id, 'court-hn-03');
      await cubit.close();
    });
  });
}
