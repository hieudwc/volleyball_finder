import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/matches/data/match_model.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';

/// Kèo trên Firestore. Gói Spark không có Cloud Functions nên việc giữ chỗ
/// làm bằng transaction phía app; Security Rules kiểm tra số chỗ, danh sách
/// người tham gia và trạng thái luôn khớp nhau (xem firestore.rules).
class FirestoreMatchRepository implements MatchRepository {
  FirestoreMatchRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _matches =>
      _firestore.collection('matches');

  DocumentReference<Map<String, dynamic>> _participant(
    String matchId,
    String userId,
  ) => _matches.doc(matchId).collection('participants').doc(userId);

  @override
  Stream<List<MatchPost>> watchUpcoming() {
    return _matches
        .where(
          'status',
          whereIn: [MatchStatus.open.name, MatchStatus.full.name],
        )
        .where('endAt', isGreaterThan: Timestamp.now())
        .orderBy('endAt')
        .limit(100)
        .snapshots()
        .map((snap) {
          final list = [for (final doc in snap.docs) MatchModel.fromDoc(doc)];
          // Sắp theo giờ bắt đầu (truy vấn phải sắp theo endAt).
          list.sort((a, b) => a.startAt.compareTo(b.startAt));
          return list;
        });
  }

  @override
  Stream<List<MatchPost>> watchMyMatches(String uid) {
    Stream<List<MatchPost>> query(Query<Map<String, dynamic>> q) => q
        .orderBy('startAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => [for (final doc in s.docs) MatchModel.fromDoc(doc)]);

    return _combine(
      query(_matches.where('hostId', isEqualTo: uid)),
      query(_matches.where('memberIds', arrayContains: uid)),
    );
  }

  @override
  Stream<MatchPost?> watchMatch(String matchId) {
    return _matches
        .doc(matchId)
        .snapshots()
        .map((doc) => doc.exists ? MatchModel.fromDoc(doc) : null);
  }

  @override
  Stream<List<MatchParticipant>> watchParticipants(String matchId) {
    return _matches
        .doc(matchId)
        .collection('participants')
        .orderBy('joinedAt')
        .snapshots()
        .map(
          (s) => [for (final doc in s.docs) MatchModel.participantFromDoc(doc)],
        );
  }

  @override
  Future<String> createMatch(MatchDraft draft) async {
    final ref = await _matches.add(MatchModel.draftToMap(draft));
    return ref.id;
  }

  @override
  Future<void> join(
    String matchId, {
    required String userId,
    required String name,
    String? avatarUrl,
  }) {
    final matchRef = _matches.doc(matchId);
    return _firestore.runTransaction((tx) async {
      final snap = await tx.get(matchRef);
      if (!snap.exists) throw const MatchException(MatchError.notFound);
      final match = MatchModel.fromDoc(snap);
      if (match.isHost(userId)) throw const MatchException(MatchError.isHost);
      if (match.isMember(userId)) {
        throw const MatchException(MatchError.alreadyJoined);
      }
      if (match.isCancelled) throw const MatchException(MatchError.cancelled);
      if (match.hasStarted(DateTime.now())) {
        throw const MatchException(MatchError.started);
      }
      if (match.isFull) throw const MatchException(MatchError.full);

      final filled = match.memberIds.length + 1;
      tx.set(_participant(matchId, userId), {
        'name': name,
        'avatarUrl': avatarUrl,
        'joinedAt': FieldValue.serverTimestamp(),
        'paid': false,
      });
      tx.update(matchRef, {
        'slotsFilled': filled,
        'memberIds': [...match.memberIds, userId],
        'status': filled >= match.slotsNeeded
            ? MatchStatus.full.name
            : MatchStatus.open.name,
      });
    });
  }

  @override
  Future<void> leave(String matchId, String userId) {
    final matchRef = _matches.doc(matchId);
    return _firestore.runTransaction((tx) async {
      final snap = await tx.get(matchRef);
      if (!snap.exists) throw const MatchException(MatchError.notFound);
      final match = MatchModel.fromDoc(snap);
      if (!match.isMember(userId)) return;
      if (match.isCancelled) throw const MatchException(MatchError.cancelled);

      final members = [...match.memberIds]..remove(userId);
      tx.delete(_participant(matchId, userId));
      tx.update(matchRef, {
        'slotsFilled': members.length,
        'memberIds': members,
        'status': MatchStatus.open.name,
      });
    });
  }

  @override
  Future<void> cancel(String matchId) {
    return _matches.doc(matchId).update({'status': MatchStatus.cancelled.name});
  }

  @override
  Future<void> setPaid(String matchId, String userId, {required bool paid}) {
    return _participant(matchId, userId).update({'paid': paid});
  }

  /// Gộp kèo mình đăng và kèo đã tham gia (bỏ trùng, mới nhất trước).
  static Stream<List<MatchPost>> _combine(
    Stream<List<MatchPost>> hosted,
    Stream<List<MatchPost>> joined,
  ) {
    List<MatchPost>? a;
    List<MatchPost>? b;
    final subs = <StreamSubscription<List<MatchPost>>>[];
    late final StreamController<List<MatchPost>> out;

    void emit() {
      if (a == null || b == null) return;
      final byId = {
        for (final m in [...a!, ...b!]) m.id: m,
      };
      out.add(
        byId.values.toList()..sort((x, y) => y.startAt.compareTo(x.startAt)),
      );
    }

    out = StreamController<List<MatchPost>>(
      onListen: () {
        subs
          ..add(
            hosted.listen((v) {
              a = v;
              emit();
            }, onError: out.addError),
          )
          ..add(
            joined.listen((v) {
              b = v;
              emit();
            }, onError: out.addError),
          );
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }
}
