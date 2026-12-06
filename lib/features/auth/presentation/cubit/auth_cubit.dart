import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/domain/auth_user.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_state.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';

/// Trạng thái đăng nhập toàn ứng dụng (đặt ở gốc widget tree).
///
/// Khi đăng nhập: tạo hồ sơ `users/{uid}` nếu chưa có, rồi theo dõi hồ sơ.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
  }) : _auth = authRepository,
       _profiles = profileRepository,
       super(const AuthState());

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<Object?>? _profileSub;

  /// Bắt đầu nghe trạng thái đăng nhập. Gọi một lần khi tạo cubit.
  void start() {
    _authSub ??= _auth.authStateChanges().listen(_onUser);
  }

  Future<void> _onUser(AuthUser? user) async {
    // Hủy luồng hồ sơ cũ nhưng không chờ: giao diện phải đổi trạng thái ngay
    // khi đăng xuất/đổi tài khoản, không đợi stream cũ đóng xong.
    unawaited(_profileSub?.cancel());
    _profileSub = null;
    if (isClosed) return;

    if (user == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      return;
    }
    emit(AuthState(status: AuthStatus.authenticated, user: user));
    try {
      final profile = await _profiles.ensureProfile(user);
      if (isClosed || state.user?.uid != user.uid) return;
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          user: user,
          profile: profile,
        ),
      );
      _profileSub = _profiles.watchProfile(user.uid).listen((p) {
        if (!isClosed && p != null && state.user?.uid == user.uid) {
          emit(
            AuthState(status: AuthStatus.authenticated, user: user, profile: p),
          );
        }
      });
    } catch (e) {
      // Vẫn coi là đã đăng nhập; trang Cá nhân hiển thị theo thông tin Auth.
      developer.log('Không tải được hồ sơ: $e', name: 'AuthCubit');
    }
  }

  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> close() async {
    await _authSub?.cancel();
    await _profileSub?.cancel();
    return super.close();
  }
}
