import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/matches/data/fake_match_repository.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';
import 'package:volleyball_finder/features/matches/presentation/cubit/match_detail_cubit.dart';
import 'package:volleyball_finder/features/matches/presentation/cubit/match_form_cubit.dart';
import 'package:volleyball_finder/features/matches/presentation/cubit/match_list_cubit.dart';
import 'package:volleyball_finder/features/matches/presentation/match_format.dart';

Future<void> flush() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  late FakeMatchRepository repo;

  setUp(() => repo = FakeMatchRepository(delay: Duration.zero));

  group('MatchPost', () {
    final start = DateTime(2026, 12, 10, 19);
    MatchPost post({int needed = 2, List<String> members = const []}) =>
        MatchPost(
          id: 'm',
          hostId: 'host',
          hostName: 'Host',
          courtId: 'c',
          courtName: 'Sân',
          startAt: start,
          endAt: start.add(const Duration(hours: 2)),
          slotsNeeded: needed,
          slotsFilled: members.length,
          memberIds: members,
        );

    test(
      'canJoin: không cho chủ kèo, người đã vào, kèo đủ hoặc đã bắt đầu',
      () {
        final before = start.subtract(const Duration(hours: 1));
        expect(post().canJoin('u1', before), isTrue);
        expect(post().canJoin('host', before), isFalse);
        expect(post(members: ['u1']).canJoin('u1', before), isFalse);
        expect(post(needed: 1, members: ['u2']).canJoin('u1', before), isFalse);
        expect(post().canJoin('u1', start), isFalse);
      },
    );
  });

  group('MatchFormat', () {
    final now = DateTime(2026, 12, 7, 10); // Thứ 2
    test('ngày', () {
      expect(MatchFormat.day(DateTime(2026, 12, 7, 19), now), 'Hôm nay');
      expect(MatchFormat.day(DateTime(2026, 12, 8, 19), now), 'Ngày mai');
      expect(MatchFormat.day(DateTime(2026, 12, 10, 19), now), 'T5, 10/12');
    });
    test('thời lượng và giá', () {
      expect(MatchFormat.duration(90), '1,5 giờ');
      expect(MatchFormat.duration(120), '2 giờ');
      expect(MatchFormat.price(0), 'Chia sau');
      expect(MatchFormat.price(50000), '50.000đ/người');
    });
  });

  group('MatchFormCubit', () {
    final now = DateTime(2026, 12, 7, 10);

    MatchFormCubit form() => MatchFormCubit(
      matchRepository: repo,
      hostId: 'host',
      hostName: 'Hiếu',
      clock: () => now,
    );

    test('mặc định 19:00 hôm nay; chưa chọn sân thì chưa đăng được', () {
      final cubit = form();
      expect(cubit.state.startAt, DateTime(2026, 12, 7, 19));
      expect(cubit.state.canSubmit(now), isFalse);
    });

    test('giờ đã qua hoặc giá sai thì không đăng được', () async {
      final court = (await FakeCourtRepository(
        simulatedDelay: Duration.zero,
      ).getCourtById('court-hn-01'))!;
      final cubit = form()..courtChanged(court);
      expect(cubit.state.canSubmit(now), isTrue);

      cubit.startChanged(8 * 60);
      expect(cubit.state.canSubmit(now), isFalse);
      cubit.startChanged(20 * 60);

      cubit.priceChanged('abc');
      expect(cubit.state.priceInvalid, isTrue);
      cubit.priceChanged('50.000');
      expect(cubit.state.price, 50000);
      expect(cubit.state.canSubmit(now), isTrue);
    });

    test('đăng kèo: lưu đủ thông tin sân, giờ, số người', () async {
      final court = (await FakeCourtRepository(
        simulatedDelay: Duration.zero,
      ).getCourtById('court-hn-01'))!;
      final cubit = form()
        ..courtChanged(court)
        ..durationChanged(90)
        ..slotsChanged(3)
        ..priceChanged('40000')
        ..noteChanged('  Mang giày  ');
      await cubit.submit();
      expect(cubit.state.status, MatchFormStatus.success);

      final created = await repo.watchMatch(cubit.state.createdId!).first;
      expect(created!.courtName, court.name);
      expect(created.district, court.district);
      expect(created.startAt, DateTime(2026, 12, 7, 19));
      expect(created.endAt, DateTime(2026, 12, 7, 20, 30));
      expect(created.slotsNeeded, 3);
      expect(created.pricePerPerson, 40000);
      expect(created.note, 'Mang giày');
      expect(created.status, MatchStatus.open);
    });
  });

  group('MatchDetailCubit', () {
    test('tham gia đến khi đủ người thì kèo chuyển "đủ người"', () async {
      // sample-1: cần 3, đã có 1.
      final cubit = MatchDetailCubit(matchRepository: repo, matchId: 'sample-1')
        ..start();
      await flush();
      expect(cubit.state.match!.slotsLeft, 2);

      expect((await cubit.join(userId: 'u1', name: 'A')).ok, isTrue);
      expect((await cubit.join(userId: 'u2', name: 'B')).ok, isTrue);
      await flush();
      expect(cubit.state.match!.status, MatchStatus.full);
      expect(cubit.state.participants.map((p) => p.name), [
        'Tuấn Nguyễn',
        'A',
        'B',
      ]);

      final late = await cubit.join(userId: 'u3', name: 'C');
      expect(late.ok, isFalse);
      expect(late.error, MatchError.full);

      // Rời kèo → mở lại.
      expect((await cubit.leave('u1')).ok, isTrue);
      await flush();
      expect(cubit.state.match!.status, MatchStatus.open);
      expect(cubit.state.match!.memberIds, ['sample-tuan', 'u2']);
      await cubit.close();
    });

    test('chủ kèo không tự tham gia; hủy kèo; đánh dấu đã đóng tiền', () async {
      final cubit = MatchDetailCubit(matchRepository: repo, matchId: 'sample-1')
        ..start();
      await flush();
      final self = await cubit.join(userId: 'sample-minh', name: 'Minh');
      expect(self.error, MatchError.isHost);

      await cubit.togglePaid(cubit.state.participants.first);
      await flush();
      expect(cubit.state.participants.first.paid, isTrue);

      await cubit.cancel();
      await flush();
      expect(cubit.state.match!.isCancelled, isTrue);
      final afterCancel = await cubit.join(userId: 'u1', name: 'A');
      expect(afterCancel.error, MatchError.cancelled);
      await cubit.close();
    });

    test('kèo không tồn tại', () async {
      final cubit = MatchDetailCubit(matchRepository: repo, matchId: 'nope')
        ..start();
      await flush();
      expect(cubit.state.status, MatchDetailStatus.notFound);
      await cubit.close();
    });
  });

  group('MatchListCubit', () {
    test('Sắp tới: không có kèo đã hủy; cập nhật realtime', () async {
      final cubit = MatchListCubit(matchRepository: repo)..start();
      await flush();
      expect(cubit.state.matches, hasLength(3));

      await repo.cancel('sample-2');
      await flush();
      expect(cubit.state.matches.map((m) => m.id), ['sample-1', 'sample-3']);
      await cubit.close();
    });

    test('Kèo của tôi: mời đăng nhập; có kèo đã tham gia', () async {
      final cubit = MatchListCubit(matchRepository: repo)..start();
      cubit.selectTab(MatchTab.mine);
      expect(cubit.state.needsSignIn, isTrue);

      cubit.userChanged('u1');
      await flush();
      expect(cubit.state.matches, isEmpty);

      await repo.join('sample-2', userId: 'u1', name: 'A');
      await flush();
      expect(cubit.state.matches.single.id, 'sample-2');
      await cubit.close();
    });
  });
}
