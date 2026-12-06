import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:volleyball_finder/features/auth/data/fake_auth_repository.dart';
import 'package:volleyball_finder/features/auth/domain/auth_failure.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_state.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:volleyball_finder/features/profile/data/fake_profile_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('AuthCubit', () {
    late FakeAuthRepository auth;
    late FakeProfileRepository profiles;
    late AuthCubit cubit;

    setUp(() {
      auth = FakeAuthRepository(delay: Duration.zero);
      profiles = FakeProfileRepository();
      cubit = AuthCubit(authRepository: auth, profileRepository: profiles)
        ..start();
    });

    tearDown(() => cubit.close());

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 10));

    test('chưa đăng nhập: unauthenticated', () async {
      await settle();
      expect(cubit.state.status, AuthStatus.unauthenticated);
    });

    test('đăng nhập Google: authenticated và tự tạo hồ sơ', () async {
      await settle();
      await auth.signInWithGoogle();
      await settle();
      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.user?.uid, FakeAuthRepository.demoGoogleUser.uid);
      expect(cubit.state.profile?.displayName, 'Người dùng demo');
      expect(cubit.state.profile?.role, 'user');
    });

    test('đăng ký email: tên hiển thị lấy từ form', () async {
      await auth.registerWithEmail(
        displayName: 'Đức Hiếu',
        email: 'hieu@example.com',
        password: '123456',
      );
      await settle();
      expect(cubit.state.profile?.displayName, 'Đức Hiếu');
      expect(cubit.state.profile?.initials, 'ĐH');
    });

    test('cập nhật hồ sơ được phát lại qua AuthCubit', () async {
      await auth.signInWithGoogle();
      await settle();
      await profiles.updateProfile(
        cubit.state.profile!.copyWith(city: 'Hà Nội'),
      );
      await settle();
      expect(cubit.state.profile?.city, 'Hà Nội');
    });

    test('đăng xuất: về unauthenticated, xóa hồ sơ khỏi state', () async {
      await auth.signInWithGoogle();
      await settle();
      await cubit.signOut();
      await settle();
      expect(cubit.state, const AuthState(status: AuthStatus.unauthenticated));
    });
  });

  group('SignInCubit', () {
    late MockAuthRepository auth;

    setUp(() => auth = MockAuthRepository());

    blocTest<SignInCubit, SignInState>(
      'đăng nhập email thành công',
      build: () {
        when(
          () => auth.signInWithEmail(email: 'a@b.vn', password: '123456'),
        ).thenAnswer((_) async {});
        return SignInCubit(authRepository: auth);
      },
      act: (c) => c.signInWithEmail('a@b.vn', '123456'),
      expect: () => const [
        SignInState(status: SignInStatus.submitting),
        SignInState(status: SignInStatus.success),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'sai mật khẩu: failure kèm mã lỗi',
      build: () {
        when(
          () => auth.signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(const AuthException(AuthError.invalidCredentials));
        return SignInCubit(authRepository: auth);
      },
      act: (c) => c.signInWithEmail('a@b.vn', 'sai'),
      expect: () => const [
        SignInState(status: SignInStatus.submitting),
        SignInState(
          status: SignInStatus.failure,
          error: AuthError.invalidCredentials,
        ),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'tự hủy chọn tài khoản Google: quay về chờ, không báo lỗi',
      build: () {
        when(
          () => auth.signInWithGoogle(),
        ).thenThrow(const AuthException(AuthError.cancelled));
        return SignInCubit(authRepository: auth);
      },
      act: (c) => c.signInWithGoogle(),
      expect: () => const [
        SignInState(status: SignInStatus.submitting),
        SignInState(),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'quên mật khẩu: resetSent',
      build: () {
        when(() => auth.sendPasswordReset(any())).thenAnswer((_) async {});
        return SignInCubit(authRepository: auth);
      },
      act: (c) => c.sendPasswordReset('a@b.vn'),
      expect: () => const [
        SignInState(status: SignInStatus.submitting),
        SignInState(status: SignInStatus.resetSent),
      ],
    );

    test('FakeAuthRepository: email đã đăng ký thì báo emailInUse', () async {
      final fake = FakeAuthRepository(delay: Duration.zero);
      await fake.registerWithEmail(
        displayName: 'A',
        email: 'a@b.vn',
        password: '123456',
      );
      expect(
        () => fake.registerWithEmail(
          displayName: 'B',
          email: 'A@B.vn',
          password: '654321',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.error,
            'error',
            AuthError.emailInUse,
          ),
        ),
      );
    });
  });
}
