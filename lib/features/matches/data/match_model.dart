import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Chuyển đổi kèo/người tham gia giữa Firestore và entity.
abstract final class MatchModel {
  static MatchPost fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final start = _date(d['startAt']) ?? DateTime.fromMillisecondsSinceEpoch(0);
    return MatchPost(
      id: doc.id,
      hostId: d['hostId'] as String? ?? '',
      hostName: d['hostName'] as String? ?? '',
      hostAvatar: d['hostAvatar'] as String?,
      contactPhone: d['contactPhone'] as String?,
      courtId: d['courtId'] as String? ?? '',
      courtName: d['courtName'] as String? ?? '',
      city: d['city'] as String? ?? '',
      district: d['district'] as String? ?? '',
      startAt: start,
      endAt: _date(d['endAt']) ?? start.add(const Duration(hours: 2)),
      skillLevel: _skill(d['skillLevel']),
      slotsNeeded: (d['slotsNeeded'] as num?)?.toInt() ?? 0,
      slotsFilled: (d['slotsFilled'] as num?)?.toInt() ?? 0,
      memberIds: [
        for (final id in (d['memberIds'] as List?) ?? const [])
          if (id is String) id,
      ],
      pricePerPerson: (d['pricePerPerson'] as num?)?.toInt() ?? 0,
      note: d['note'] as String? ?? '',
      status: MatchStatus.values.firstWhere(
        (s) => s.name == d['status'],
        orElse: () => MatchStatus.open,
      ),
      createdAt: _date(d['createdAt']),
    );
  }

  static Map<String, Object?> draftToMap(MatchDraft draft) => {
    'hostId': draft.hostId,
    'hostName': draft.hostName,
    'hostAvatar': draft.hostAvatar,
    'contactPhone': draft.contactPhone,
    'courtId': draft.courtId,
    'courtName': draft.courtName,
    'city': draft.city,
    'district': draft.district,
    'startAt': Timestamp.fromDate(draft.startAt),
    'endAt': Timestamp.fromDate(draft.endAt),
    'skillLevel': draft.skillLevel?.name,
    'slotsNeeded': draft.slotsNeeded,
    'slotsFilled': 0,
    'memberIds': <String>[],
    'pricePerPerson': draft.pricePerPerson,
    'note': draft.note,
    'status': MatchStatus.open.name,
    'createdAt': FieldValue.serverTimestamp(),
  };

  static MatchParticipant participantFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const <String, dynamic>{};
    return MatchParticipant(
      userId: doc.id,
      name: d['name'] as String? ?? '',
      avatarUrl: d['avatarUrl'] as String?,
      joinedAt: _date(d['joinedAt']),
      paid: d['paid'] as bool? ?? false,
    );
  }

  static DateTime? _date(Object? v) => v is Timestamp ? v.toDate() : null;

  static SkillLevel? _skill(Object? v) {
    for (final s in SkillLevel.values) {
      if (s.name == v) return s;
    }
    return null;
  }
}
