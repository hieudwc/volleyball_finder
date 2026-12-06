import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/app_chip.dart';
import 'package:volleyball_finder/core/widgets/form_widgets.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';
import 'package:volleyball_finder/features/profile/presentation/cubit/profile_edit_cubit.dart';
import 'package:volleyball_finder/features/profile/presentation/widgets/profile_avatar.dart';

/// Chỉnh sửa hồ sơ (Figma › 06 › 6.5), mở dạng màn toàn màn hình.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.read<AuthCubit>().state.profile;
    if (profile == null) {
      // Hồ sơ chưa tải xong (hiếm): quay lại thay vì hiện form rỗng.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Navigator.of(context).maybePop(),
      );
      return const Scaffold(body: Center(child: CupertinoActivityIndicator()));
    }
    return BlocProvider(
      create: (_) => ProfileEditCubit(
        initial: profile,
        profileRepository: getIt<ProfileRepository>(),
      ),
      child: _EditProfileView(initial: profile),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView({required this.initial});

  final UserProfile initial;

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  late final _name = TextEditingController(text: widget.initial.displayName);
  late final _phone = TextEditingController(text: widget.initial.phone ?? '');
  late final _district = TextEditingController(text: widget.initial.district);
  late final _city = TextEditingController(text: widget.initial.city);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _district.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileEditCubit>();
    return BlocConsumer<ProfileEditCubit, ProfileEditState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.status == ProfileEditStatus.saved) {
          messenger.showSnackBar(
            const SnackBar(content: Text(AppStrings.profileSaved)),
          );
          Navigator.of(context).maybePop();
        } else if (state.status == ProfileEditStatus.failure) {
          messenger.showSnackBar(
            const SnackBar(content: Text(AppStrings.profileSaveError)),
          );
        }
      },
      builder: (context, state) {
        final draft = state.draft;
        final saving = state.status == ProfileEditStatus.saving;
        return Scaffold(
          appBar: AppBar(
            leadingWidth: 72,
            leading: Center(
              child: Pressable(
                onTap: saving ? null : () => Navigator.of(context).maybePop(),
                child: Text(
                  AppStrings.cancel,
                  style: AppTextStyles.body.copyWith(color: AppColors.primary),
                ),
              ),
            ),
            title: const Text(AppStrings.profileTitle),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: saving
                      ? const CupertinoActivityIndicator()
                      : Pressable(
                          onTap: state.canSave ? cubit.save : null,
                          child: Text(
                            AppStrings.save,
                            style: AppTextStyles.headline.copyWith(
                              color: state.canSave
                                  ? AppColors.primary
                                  : AppColors.tertiaryLabel,
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Center(
                child: ProfileAvatar(
                  initials: draft.initials,
                  photoUrl: draft.photoUrl,
                  size: 88,
                ),
              ),
              const SizedBox(height: 24),
              InsetGroup(
                header: AppStrings.infoTitle,
                children: [
                  FormFieldRow(
                    label: AppStrings.nameLabel,
                    controller: _name,
                    hintText: AppStrings.nameHint,
                    textCapitalization: TextCapitalization.words,
                    onChanged: cubit.nameChanged,
                  ),
                  FormFieldRow(
                    label: AppStrings.phoneZaloLabel,
                    controller: _phone,
                    hintText: AppStrings.phoneZaloHint,
                    keyboardType: TextInputType.phone,
                    onChanged: cubit.phoneChanged,
                  ),
                  FormFieldRow(
                    label: AppStrings.districtLabel,
                    controller: _district,
                    hintText: 'Cầu Giấy',
                    textCapitalization: TextCapitalization.words,
                    onChanged: cubit.districtChanged,
                  ),
                  FormFieldRow(
                    label: AppStrings.cityLabel,
                    controller: _city,
                    hintText: 'Hà Nội',
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onChanged: cubit.cityChanged,
                  ),
                  ListRowTile(
                    title: AppStrings.emailLabel,
                    value: draft.email ?? '',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const SectionHeader(AppStrings.positionsEditTitle),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secondaryGroupedBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final pos in PlayerPosition.values)
                      AppChip(
                        label: pos.label,
                        selected: draft.positions.contains(pos),
                        onTap: () => cubit.togglePosition(pos),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(AppStrings.skillTitle),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.secondaryGroupedBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: AppSegmented(
                  labels: [for (final s in SkillLevel.values) s.label],
                  selectedIndex: draft.skillLevel?.index ?? -1,
                  onChanged: (i) => cubit.skillChanged(SkillLevel.values[i]),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  AppStrings.emailReadonlyNote,
                  style: AppTextStyles.footnote.copyWith(
                    color: AppColors.secondaryLabel,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
