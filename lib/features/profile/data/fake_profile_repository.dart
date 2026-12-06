import 'dart:async';

import 'package:volleyball_finder/features/auth/domain/auth_user.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

/// Hồ sơ lưu trong bộ nhớ (chạy offline với USE_FAKE_DATA, và cho test).
class FakeProfileRepository implements ProfileRepository {
  final Map<String, UserProfile> _profiles = {};
  final _controller = StreamController<UserProfile>.broadcast();

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    yield _profiles[uid];
    yield* _controller.stream.where((p) => p.uid == uid);
  }

  @override
  Future<UserProfile> ensureProfile(AuthUser user) async {
    return _profiles.putIfAbsent(
      user.uid,
      () => UserProfile(
        uid: user.uid,
        displayName: user.displayName?.trim().isNotEmpty ?? false
            ? user.displayName!.trim()
            : (user.email?.split('@').first ?? 'Người chơi'),
        email: user.email,
        photoUrl: user.photoUrl,
      ),
    );
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    _profiles[profile.uid] = profile;
    _controller.add(profile);
  }
}
