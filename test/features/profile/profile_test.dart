import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:volleyball_finder/features/profile/data/user_profile_model.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';
import 'package:volleyball_finder/features/profile/presentation/cubit/profile_edit_cubit.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  const base = UserProfile(uid: 'u1', displayName: 'Đức Hiếu', email: 'h@x.vn');

  setUpAll(() => registerFallbackValue(base));

  group('UserProfile', () {
    test('initials và area', () {
      expect(base.initials, 'ĐH');
      expect(const UserProfile(uid: 'x', displayName: 'minh').initials, 'M');
      expect(
        base.copyWith(district: 'Cầu Giấy', city: 'Hà Nội').area,
        'Cầu Giấy, Hà Nội',
      );
      expect(base.area, '');
    });
  });

  group('UserProfileModel', () {
    test('fromMap đọc đúng, bỏ qua vị trí lạ', () {
      final p = UserProfileModel.fromMap('u1', {
        'displayName': 'Đức Hiếu',
        'email': 'h@x.vn',
        'avatarUrl': '',
        'phone': ' 0912345678 ',
        'positions': ['setter', 'libero', 'goalkeeper'],
        'skillLevel': 'intermediate',
        'city': 'Hà Nội',
        'district': 'Cầu Giấy',
        'role': 'admin',
      });
      expect(p.positions, [PlayerPosition.setter, PlayerPosition.libero]);
      expect(p.skillLevel, SkillLevel.intermediate);
      expect(p.phone, '0912345678');
      expect(p.photoUrl, isNull);
      expect(p.role, 'admin');
    });

    test('editableFields không chứa role, email, createdAt', () {
      final map = UserProfileModel.editableFields(
        base.copyWith(phone: '  ', positions: [PlayerPosition.opposite]),
      );
      expect(map.keys, isNot(contains('role')));
      expect(map.keys, isNot(contains('email')));
      expect(map['phone'], isNull);
      expect(map['positions'], ['opposite']);
    });
  });

  group('ProfileEditCubit', () {
    late MockProfileRepository repo;
    setUp(() => repo = MockProfileRepository());

    test('chọn vị trí giữ thứ tự cố định, bấm lại thì bỏ chọn', () {
      final c = ProfileEditCubit(initial: base, profileRepository: repo);
      c.togglePosition(PlayerPosition.libero);
      c.togglePosition(PlayerPosition.setter);
      expect(c.state.draft.positions, [
        PlayerPosition.setter,
        PlayerPosition.libero,
      ]);
      c.togglePosition(PlayerPosition.libero);
      expect(c.state.draft.positions, [PlayerPosition.setter]);
      c.close();
    });

    test('tên rỗng thì không lưu được', () {
      final c = ProfileEditCubit(initial: base, profileRepository: repo);
      c.nameChanged('   ');
      expect(c.state.canSave, isFalse);
      c.close();
    });

    blocTest<ProfileEditCubit, ProfileEditState>(
      'lưu: saving rồi saved, gửi tên đã bỏ khoảng trắng',
      build: () {
        when(() => repo.updateProfile(any())).thenAnswer((_) async {});
        return ProfileEditCubit(initial: base, profileRepository: repo);
      },
      act: (c) async {
        c.nameChanged('  Hiếu  ');
        await c.save();
      },
      skip: 1,
      expect: () => [
        isA<ProfileEditState>().having(
          (s) => s.status,
          'status',
          ProfileEditStatus.saving,
        ),
        isA<ProfileEditState>().having(
          (s) => s.status,
          'status',
          ProfileEditStatus.saved,
        ),
      ],
      verify: (_) {
        final saved =
            verify(() => repo.updateProfile(captureAny())).captured.single
                as UserProfile;
        expect(saved.displayName, 'Hiếu');
      },
    );

    blocTest<ProfileEditCubit, ProfileEditState>(
      'lỗi khi lưu: failure, giữ bản nháp',
      build: () {
        when(() => repo.updateProfile(any())).thenThrow(Exception('offline'));
        return ProfileEditCubit(initial: base, profileRepository: repo);
      },
      act: (c) => c.save(),
      expect: () => [
        isA<ProfileEditState>().having(
          (s) => s.status,
          'status',
          ProfileEditStatus.saving,
        ),
        isA<ProfileEditState>()
            .having((s) => s.status, 'status', ProfileEditStatus.failure)
            .having((s) => s.draft, 'draft', base),
      ],
    );
  });
}
