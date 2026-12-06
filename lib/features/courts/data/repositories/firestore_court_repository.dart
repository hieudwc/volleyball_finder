import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/courts/data/models/court_model.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';

/// Đọc dữ liệu sân từ collection `courts` trên Cloud Firestore.
///
/// Firestore không hỗ trợ tìm chuỗi con, nên lọc theo loại sân ở phía server
/// và tìm theo từ khóa (không dấu) ở phía app. Cách này ổn khi mỗi thành phố
/// có vài trăm sân; nhiều hơn thì cần dịch vụ tìm kiếm riêng.
class FirestoreCourtRepository implements CourtRepository {
  FirestoreCourtRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _courts =>
      _firestore.collection('courts');

  @override
  Future<List<Court>> getCourts({
    CourtFilter filter = const CourtFilter(),
  }) async {
    Query<Map<String, dynamic>> query = _courts.where(
      'status',
      isEqualTo: CourtStatus.active.name,
    );
    final type = filter.type;
    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    final snapshot = await query.get();
    final courts = <Court>[
      for (final doc in snapshot.docs) ?_tryParse(doc),
    ].where(filter.matches).toList();

    // Sân được đánh giá cao lên trước, cùng điểm thì theo tên.
    courts.sort((a, b) {
      final byRating = b.ratingAvg.compareTo(a.ratingAvg);
      return byRating != 0 ? byRating : a.name.compareTo(b.name);
    });
    return courts;
  }

  @override
  Future<Court?> getCourtById(String id) async {
    final doc = await _courts.doc(id).get();
    if (!doc.exists) return null;
    return _tryParse(doc);
  }

  @override
  Future<List<Court>> getCourtsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    // Truy vấn `whereIn` nhận tối đa 30 giá trị mỗi lần.
    const chunk = 30;
    final byId = <String, Court>{};
    for (var i = 0; i < ids.length; i += chunk) {
      final part = ids.sublist(
        i,
        i + chunk > ids.length ? ids.length : i + chunk,
      );
      final snap = await _courts
          .where(FieldPath.documentId, whereIn: part)
          .get();
      for (final doc in snap.docs) {
        final court = _tryParse(doc);
        if (court != null) byId[court.id] = court;
      }
    }
    return [for (final id in ids) ?byId[id]];
  }

  /// Bỏ qua document sai cấu trúc thay vì làm hỏng cả danh sách.
  Court? _tryParse(DocumentSnapshot<Map<String, dynamic>> doc) {
    try {
      return CourtModel.fromFirestore(doc);
    } on FormatException catch (e) {
      developer.log(e.message, name: 'FirestoreCourtRepository');
      return null;
    }
  }
}
