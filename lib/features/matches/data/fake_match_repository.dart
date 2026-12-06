import 'dart:async';

import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Kèo lưu trong bộ nhớ (chạy `USE_FAKE_DATA` và test), có vài kèo mẫu tính
/// theo giờ hiện tại. Phát lại ngay khi có thay đổi như Firestore realtime.
class FakeMatchRepository implements MatchRepository {
  FakeMatchRepository({
    this.delay = const Duration(milliseconds: 300),
    bool seedSamples = true,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    if (seedSamples) _seed();
  }

  final Duration delay;
  final DateTime Function() _now;

  final Map<String, MatchPost> _matches = {};
  final Map<String, List<MatchParticipant>> _participants = {};
  final StreamController<void> _changes = StreamController.broadcast();
  int _nextId = 1;

  void _seed() {
    final today = _now();
    DateTime at(int days, int hour) =>
        DateTime(today.year, today.month, today.day + days, hour);

    void add(MatchPost m, List<MatchParticipant> people) {
      _matches[m.id] = m;
      _participants[m.id] = people;
    }

    add(
      MatchPost(
        id: 'sample-1',
        hostId: 'sample-minh',
        hostName: 'Minh Anh',
        contactPhone: '0912345678',
        courtId: 'court-hn-01',
        courtName: 'Nhà thi đấu Cầu Giấy',
        city: 'Hà Nội',
        district: 'Cầu Giấy',
        startAt: at(1, 19),
        endAt: at(1, 21),
        skillLevel: SkillLevel.intermediate,
        slotsNeeded: 3,
        slotsFilled: 1,
        memberIds: const ['sample-tuan'],
        pricePerPerson: 50000,
        note: 'Đánh 6 người, ai có giày sân gỗ thì mang theo nhé.',
        createdAt: today,
      ),
      [MatchParticipant(userId: 'sample-tuan', name: 'Tuấn Nguyễn')],
    );
    add(
      MatchPost(
        id: 'sample-2',
        hostId: 'sample-lan',
        hostName: 'Lan Phạm',
        courtId: 'court-hn-05',
        courtName: 'Sân bóng chuyền bãi biển Mỹ Đình',
        city: 'Hà Nội',
        district: 'Nam Từ Liêm',
        startAt: at(2, 17),
        endAt: at(2, 19),
        slotsNeeded: 2,
        pricePerPerson: 70000,
        note: 'Bóng chuyền bãi biển 2 vs 2, giao lưu vui vẻ.',
        createdAt: today,
      ),
      const [],
    );
    add(
      MatchPost(
        id: 'sample-3',
        hostId: 'sample-hung',
        hostName: 'Hùng Trần',
        courtId: 'court-hn-03',
        courtName: 'Sân bóng chuyền Công viên Thống Nhất',
        city: 'Hà Nội',
        district: 'Đống Đa',
        startAt: at(3, 6),
        endAt: at(3, 8),
        skillLevel: SkillLevel.beginner,
        slotsNeeded: 1,
        slotsFilled: 1,
        memberIds: const ['sample-mai'],
        status: MatchStatus.full,
        createdAt: today,
      ),
      [MatchParticipant(userId: 'sample-mai', name: 'Mai Hoàng', paid: true)],
    );
  }

  /// Phát giá trị hiện tại ngay khi nghe rồi phát lại sau mỗi thay đổi.
  Stream<T> _watch<T>(T Function() read) {
    StreamSubscription<void>? sub;
    late final StreamController<T> out;
    out = StreamController<T>(
      onListen: () {
        sub = _changes.stream.listen((_) => out.add(read()));
        Future<void>.delayed(delay, () {
          if (!out.isClosed) out.add(read());
        });
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Stream<List<MatchPost>> watchUpcoming() => _watch(() {
    final now = _now();
    return _matches.values
        .where((m) => !m.isCancelled && m.endAt.isAfter(now))
        .toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  });

  @override
  Stream<List<MatchPost>> watchMyMatches(String uid) => _watch(
    () =>
        _matches.values
            .where((m) => m.hostId == uid || m.memberIds.contains(uid))
            .toList()
          ..sort((a, b) => b.startAt.compareTo(a.startAt)),
  );

  @override
  Stream<MatchPost?> watchMatch(String matchId) =>
      _watch(() => _matches[matchId]);

  @override
  Stream<List<MatchParticipant>> watchParticipants(String matchId) =>
      _watch(() => List.unmodifiable(_participants[matchId] ?? const []));

  @override
  Future<String> createMatch(MatchDraft draft) async {
    await Future<void>.delayed(delay);
    final id = 'match-${_nextId++}';
    _matches[id] = MatchPost(
      id: id,
      hostId: draft.hostId,
      hostName: draft.hostName,
      hostAvatar: draft.hostAvatar,
      contactPhone: draft.contactPhone,
      courtId: draft.courtId,
      courtName: draft.courtName,
      city: draft.city,
      district: draft.district,
      startAt: draft.startAt,
      endAt: draft.endAt,
      skillLevel: draft.skillLevel,
      slotsNeeded: draft.slotsNeeded,
      pricePerPerson: draft.pricePerPerson,
      note: draft.note,
      createdAt: _now(),
    );
    _participants[id] = [];
    _changes.add(null);
    return id;
  }

  @override
  Future<void> join(
    String matchId, {
    required String userId,
    required String name,
    String? avatarUrl,
  }) async {
    await Future<void>.delayed(delay);
    final m = _matches[matchId];
    if (m == null) throw const MatchException(MatchError.notFound);
    if (m.isHost(userId)) throw const MatchException(MatchError.isHost);
    if (m.isMember(userId)) {
      throw const MatchException(MatchError.alreadyJoined);
    }
    if (m.isCancelled) throw const MatchException(MatchError.cancelled);
    if (m.hasStarted(_now())) throw const MatchException(MatchError.started);
    if (m.isFull) throw const MatchException(MatchError.full);

    final members = [...m.memberIds, userId];
    _matches[matchId] = _copy(m, members: members);
    _participants[matchId] = [
      ...?_participants[matchId],
      MatchParticipant(
        userId: userId,
        name: name,
        avatarUrl: avatarUrl,
        joinedAt: _now(),
      ),
    ];
    _changes.add(null);
  }

  @override
  Future<void> leave(String matchId, String userId) async {
    await Future<void>.delayed(delay);
    final m = _matches[matchId];
    if (m == null) throw const MatchException(MatchError.notFound);
    if (!m.isMember(userId)) return;
    if (m.isCancelled) throw const MatchException(MatchError.cancelled);
    _matches[matchId] = _copy(m, members: [...m.memberIds]..remove(userId));
    _participants[matchId]?.removeWhere((p) => p.userId == userId);
    _changes.add(null);
  }

  @override
  Future<void> cancel(String matchId) async {
    await Future<void>.delayed(delay);
    final m = _matches[matchId];
    if (m == null) throw const MatchException(MatchError.notFound);
    _matches[matchId] = _copy(m, status: MatchStatus.cancelled);
    _changes.add(null);
  }

  @override
  Future<void> setPaid(
    String matchId,
    String userId, {
    required bool paid,
  }) async {
    final list = _participants[matchId];
    if (list == null) return;
    final i = list.indexWhere((p) => p.userId == userId);
    if (i < 0) return;
    final p = list[i];
    list[i] = MatchParticipant(
      userId: p.userId,
      name: p.name,
      avatarUrl: p.avatarUrl,
      joinedAt: p.joinedAt,
      paid: paid,
    );
    _changes.add(null);
  }

  /// Bản sao với danh sách người tham gia/trạng thái mới; số chỗ và trạng
  /// đủ/thiếu người tính lại như transaction thật.
  static MatchPost _copy(
    MatchPost m, {
    List<String>? members,
    MatchStatus? status,
  }) {
    final ids = members ?? m.memberIds;
    return MatchPost(
      id: m.id,
      hostId: m.hostId,
      hostName: m.hostName,
      hostAvatar: m.hostAvatar,
      contactPhone: m.contactPhone,
      courtId: m.courtId,
      courtName: m.courtName,
      city: m.city,
      district: m.district,
      startAt: m.startAt,
      endAt: m.endAt,
      skillLevel: m.skillLevel,
      slotsNeeded: m.slotsNeeded,
      slotsFilled: ids.length,
      memberIds: List.unmodifiable(ids),
      pricePerPerson: m.pricePerPerson,
      note: m.note,
      status:
          status ??
          (ids.length >= m.slotsNeeded ? MatchStatus.full : MatchStatus.open),
      createdAt: m.createdAt,
    );
  }
}
