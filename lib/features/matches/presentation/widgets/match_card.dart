import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/utils/name_initials.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/presentation/match_format.dart';
import 'package:volleyball_finder/features/profile/presentation/widgets/profile_avatar.dart';

/// Nhãn trạng thái kèo: "Thiếu 2 người" (cam), "Đủ người", "Đã hủy"...
class MatchStatusPill extends StatelessWidget {
  const MatchStatusPill({super.key, required this.match, required this.now});

  final MatchPost match;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final (String label, Color fg, Color bg) = switch (match) {
      _ when match.isCancelled => (
        AppStrings.matchCancelled,
        AppColors.red,
        AppColors.red.withValues(alpha: 0.12),
      ),
      _ when match.hasEnded(now) => (
        AppStrings.matchEnded,
        AppColors.secondaryLabel,
        AppColors.tertiaryFill,
      ),
      _ when match.hasStarted(now) => (
        AppStrings.matchStarted,
        AppColors.green,
        AppColors.green.withValues(alpha: 0.12),
      ),
      _ when match.isFull => (
        AppStrings.matchFull,
        AppColors.secondaryLabel,
        AppColors.tertiaryFill,
      ),
      _ => (
        '${AppStrings.slotsLeftPrefix} ${match.slotsLeft} '
            '${AppStrings.slotsLeftSuffix}',
        AppColors.primary,
        AppColors.primarySoft,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.footnoteEmphasized.copyWith(color: fg),
      ),
    );
  }
}

/// Thẻ kèo trong danh sách.
class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    required this.now,
    this.userId,
    this.onTap,
  });

  final MatchPost match;
  final DateTime now;
  final String? userId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final mine = match.isHost(userId);
    final joined = match.isMember(userId);
    final faded = match.isCancelled || match.hasEnded(now);
    return Pressable(
      onTap: onTap,
      pressedOpacity: 0.7,
      child: Opacity(
        opacity: faded ? 0.6 : 1,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondaryGroupedBackground,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    AppIcons.calendar,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      MatchFormat.when(match, now),
                      style: AppTextStyles.subheadlineEmphasized.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  MatchStatusPill(match: match, now: now),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                match.courtName,
                style: AppTextStyles.headline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (match.district.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  match.district,
                  style: AppTextStyles.footnote.copyWith(
                    color: AppColors.secondaryLabel,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  AppTag(
                    label: match.skillLevel?.label ?? AppStrings.anySkill,
                    icon: AppIcons.players,
                  ),
                  AppTag(
                    label: MatchFormat.price(match.pricePerPerson),
                    icon: AppIcons.price,
                  ),
                  if (mine)
                    const AppTag(label: AppStrings.yourMatch, brand: true),
                  if (joined)
                    const AppTag(label: AppStrings.joined, brand: true),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ProfileAvatar(
                    initials: nameInitials(match.hostName),
                    photoUrl: match.hostAvatar,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${AppStrings.hostedBy}: ${match.hostName}',
                      style: AppTextStyles.footnote.copyWith(
                        color: AppColors.secondaryLabel,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${match.slotsFilled}/${match.slotsNeeded}',
                    style: AppTextStyles.footnoteEmphasized.copyWith(
                      color: AppColors.secondaryLabel,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    AppIcons.players,
                    size: 15,
                    color: AppColors.secondaryLabel,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
