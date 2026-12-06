import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/app_chip.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/inset_group.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/auth/domain/auth_user.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:volleyball_finder/features/auth/presentation/cubit/auth_state.dart';
import 'package:volleyball_finder/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';
import 'package:volleyball_finder/features/profile/presentation/widgets/profile_avatar.dart';

/// Tab "Cá nhân" (Figma › 06 › 6.4). Chưa đăng nhập thì mời đăng nhập.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            switch (state.status) {
              case AuthStatus.unknown:
                return const Center(
                  child: CupertinoActivityIndicator(radius: 14),
                );
              case AuthStatus.unauthenticated:
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LargeTitleHeader(title: AppStrings.tabProfile),
                    Expanded(
                      child: EmptyView(
                        title: AppStrings.signInToContinueTitle,
                        subtitle: AppStrings.signInToContinueDetail,
                        icon: AppIcons.person,
                        brandIcon: true,
                        actionLabel: AppStrings.signIn,
                        onAction: () => context.push('/sign-in'),
                      ),
                    ),
                  ],
                );
              case AuthStatus.authenticated:
                return _SignedInView(user: state.user!, profile: state.profile);
            }
          },
        ),
      ),
    );
  }
}

class _SignedInView extends StatelessWidget {
  const _SignedInView({required this.user, this.profile});

  final AuthUser user;
  final UserProfile? profile;

  Future<void> _confirmSignOut(BuildContext context) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text(AppStrings.signOutConfirm),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.signOut),
          ),
        ],
      ),
    );
    if ((ok ?? false) && context.mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final name = p?.displayName.isNotEmpty ?? false
        ? p!.displayName
        : (user.displayName ?? user.email ?? '');
    final subtitle = [
      if (p?.area.isNotEmpty ?? false) p!.area,
      if (p?.skillLevel != null) p!.skillLevel!.label,
    ].join(' · ');
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListView(
      padding: EdgeInsets.only(bottom: bottomInset + 24),
      children: [
        const LargeTitleHeader(title: AppStrings.tabProfile),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Thẻ hồ sơ
              Pressable(
                onTap: p == null ? null : () => context.push('/profile/edit'),
                pressedOpacity: 0.85,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryGroupedBackground,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    children: [
                      ProfileAvatar(
                        initials: p?.initials ?? '?',
                        photoUrl: p?.photoUrl ?? user.photoUrl,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: AppTextStyles.title3),
                            const SizedBox(height: 3),
                            Text(
                              subtitle.isEmpty ? (user.email ?? '') : subtitle,
                              style: AppTextStyles.subheadline.copyWith(
                                color: AppColors.secondaryLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (p != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            AppStrings.edit,
                            style: AppTextStyles.footnoteEmphasized.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Vị trí chơi
              const SectionHeader(AppStrings.positionsTitle),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secondaryGroupedBackground,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: (p?.positions.isEmpty ?? true)
                    ? Text(
                        AppStrings.notSet,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.secondaryLabel,
                        ),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final pos in p!.positions)
                            AppChip(label: pos.label, selected: true),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              InsetGroup(
                header: AppStrings.activityTitle,
                dividerInset: 57,
                children: [
                  ListRowTile(
                    icon: AppIcons.heart,
                    title: AppStrings.myFavorites,
                    value:
                        '${context.select<FavoritesCubit, int>((c) => c.state.ids.length)}',
                    showChevron: true,
                    onTap: () => context.go('/favorites'),
                  ),
                  ListRowTile(
                    icon: AppIcons.star,
                    title: AppStrings.myReviews,
                    showChevron: true,
                    onTap: () => context.push('/profile/reviews'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              InsetGroup(
                header: AppStrings.settingsTitle,
                dividerInset: 57,
                children: [
                  ListRowTile(
                    icon: CupertinoIcons.mail,
                    title: AppStrings.emailLabel,
                    value: user.email ?? '',
                  ),
                  ListRowTile(
                    icon: AppIcons.nearMe,
                    title: AppStrings.locationPermission,
                    showChevron: true,
                    onTap: () => getIt<LocationService>().openAppSettings(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              InsetGroup(
                children: [
                  Pressable(
                    onTap: () => _confirmSignOut(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        AppStrings.signOut,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
