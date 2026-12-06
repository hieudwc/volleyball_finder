import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/utils/currency_formatter.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_placeholder_image.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_ui.dart';

/// Card sân trong danh sách (Figma › Components › Card/Court).
class CourtCard extends StatelessWidget {
  const CourtCard({
    super.key,
    required this.court,
    required this.onTap,
    this.onFavoriteRemoving,
    this.distanceText,
  });

  final Court court;
  final VoidCallback onTap;

  /// Gọi ngay khi bấm bỏ tim một sân đã lưu (vd. để hiện nút Hoàn tác).
  final VoidCallback? onFavoriteRemoving;

  /// Khoảng cách đã định dạng (vd. `1,2 km`), `null` nếu chưa có vị trí.
  final String? distanceText;

  @override
  Widget build(BuildContext context) {
    final amenities = court.amenities.take(3).toList();
    return Pressable(
      onTap: onTap,
      pressedOpacity: 0.85,
      semanticLabel: court.name,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: ColoredBox(
          color: AppColors.secondaryGroupedBackground,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  CourtPlaceholderImage(type: court.type),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: OverlayBadge(
                      label: court.type.label,
                      icon: court.type.icon,
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: FavoriteButton(
                      courtId: court.id,
                      onRemoving: onFavoriteRemoving,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            court.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.headline,
                          ),
                        ),
                        const SizedBox(width: 8),
                        RatingView(
                          ratingAvg: court.ratingAvg,
                          ratingCount: court.ratingCount,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          AppIcons.pin,
                          size: 14,
                          color: AppColors.secondaryLabel,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${court.address}, ${court.district}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.subheadline.copyWith(
                              color: AppColors.secondaryLabel,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: CurrencyFormatter.formatPriceRange(
                                    court.priceMin,
                                    court.priceMax,
                                  ),
                                  style: AppTextStyles.subheadlineEmphasized
                                      .copyWith(color: AppColors.primary),
                                ),
                                TextSpan(
                                  text: AppStrings.perHourSuffix,
                                  style: AppTextStyles.footnote.copyWith(
                                    color: AppColors.secondaryLabel,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (distanceText != null) ...[
                          const Icon(
                            AppIcons.nearMeFill,
                            size: 12,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            distanceText!,
                            style: AppTextStyles.footnoteEmphasized.copyWith(
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (amenities.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final a in amenities)
                            AppTag(label: a.label, icon: a.icon),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
