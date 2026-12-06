import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/favorites/domain/favorites_repository.dart';

/// Lưu sân yêu thích ở `users/{uid}/favorites/{courtId}`:
/// `{courtId, addedAt}`. Id document chính là id sân nên không bị trùng.
class FirestoreFavoritesRepository implements FavoritesRepository {
  FirestoreFavoritesRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _firestore.collection('users').doc(uid).collection('favorites');

  @override
  Stream<List<String>> watchFavoriteIds(String uid) {
    return _favorites(uid)
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snap) => [for (final doc in snap.docs) doc.id]);
  }

  @override
  Future<void> addFavorite(String uid, String courtId) {
    return _favorites(uid).doc(courtId).set({
      'courtId': courtId,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeFavorite(String uid, String courtId) {
    return _favorites(uid).doc(courtId).delete();
  }
}
