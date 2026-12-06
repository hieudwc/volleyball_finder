import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

enum ProfileEditStatus { editing, saving, saved, failure }

class ProfileEditState extends Equatable {
  const ProfileEditState({
    required this.draft,
    this.status = ProfileEditStatus.editing,
  });

  final UserProfile draft;
  final ProfileEditStatus status;

  bool get canSave =>
      draft.displayName.trim().isNotEmpty && status != ProfileEditStatus.saving;

  ProfileEditState copyWith({UserProfile? draft, ProfileEditStatus? status}) =>
      ProfileEditState(
        draft: draft ?? this.draft,
        status: status ?? ProfileEditStatus.editing,
      );

  @override
  List<Object?> get props => [draft, status];
}

/// Chỉnh sửa hồ sơ: giữ bản nháp, chỉ ghi lên server khi bấm Lưu.
class ProfileEditCubit extends Cubit<ProfileEditState> {
  ProfileEditCubit({
    required UserProfile initial,
    required ProfileRepository profileRepository,
  }) : _profiles = profileRepository,
       super(ProfileEditState(draft: initial));

  final ProfileRepository _profiles;

  void nameChanged(String v) =>
      emit(state.copyWith(draft: state.draft.copyWith(displayName: v)));

  void phoneChanged(String v) => emit(
    state.copyWith(
      draft: v.trim().isEmpty
          ? state.draft.copyWith(clearPhone: true)
          : state.draft.copyWith(phone: v),
    ),
  );

  void districtChanged(String v) =>
      emit(state.copyWith(draft: state.draft.copyWith(district: v)));

  void cityChanged(String v) =>
      emit(state.copyWith(draft: state.draft.copyWith(city: v)));

  void togglePosition(PlayerPosition p) {
    final current = state.draft.positions;
    final next = current.contains(p)
        ? current.where((x) => x != p).toList()
        // Giữ thứ tự cố định theo enum để hiển thị nhất quán.
        : PlayerPosition.values
              .where((x) => x == p || current.contains(x))
              .toList();
    emit(state.copyWith(draft: state.draft.copyWith(positions: next)));
  }

  void skillChanged(SkillLevel level) =>
      emit(state.copyWith(draft: state.draft.copyWith(skillLevel: level)));

  Future<void> save() async {
    if (!state.canSave) return;
    emit(state.copyWith(status: ProfileEditStatus.saving));
    try {
      await _profiles.updateProfile(
        state.draft.copyWith(displayName: state.draft.displayName.trim()),
      );
      if (!isClosed) emit(state.copyWith(status: ProfileEditStatus.saved));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(status: ProfileEditStatus.failure));
    }
  }
}
