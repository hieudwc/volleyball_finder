import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/auth/domain/auth_user.dart';
import 'package:volleyball_finder/features/profile/data/user_profile_model.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Hồ sơ người dùng trên Firestore (`users/{uid}`).
///
/// Security Rules chỉ cho chủ tài khoản đọc/ghi hồ sơ của mình và không cho
/// đổi `role`/`createdAt`.
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Stream<UserProfile?> watchProfile(String uid) => _doc(uid).snapshots().map(
    (snap) => snap.exists && snap.data() != null
        ? UserProfileModel.fromMap(uid, snap.data()!)
        : null,
  );

  @override
  Future<UserProfile> ensureProfile(AuthUser user) async {
    final ref = _doc(user.uid);
    final snap = await ref.get();
    if (snap.exists && snap.data() != null) {
      return UserProfileModel.fromMap(user.uid, snap.data()!);
    }
    final name = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (user.email?.split('@').first ?? 'Người chơi');
    final data = <String, dynamic>{
      'displayName': name,
      'email': user.email,
      'avatarUrl': user.photoUrl,
      'phone': null,
      'positions': <String>[],
      'skillLevel': null,
      'city': '',
      'district': '',
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await ref.set(data);
    return UserProfileModel.fromMap(user.uid, data);
  }

  @override
  Future<void> updateProfile(UserProfile profile) => _doc(profile.uid).update({
    ...UserProfileModel.editableFields(profile),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}
