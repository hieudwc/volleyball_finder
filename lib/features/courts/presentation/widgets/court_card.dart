import 'package:flutter/material.dart';
import 'package:volleyball_finder/app/theme.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/utils/currency_formatter.dart';
import 'package:volleyball_finder/core/widgets/court_tag.dart';
import 'package:volleyball_finder/core/widgets/rating_stars.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_placeholder_image.dart';

/// Card hiển thị thông tin tóm tắt của một sân bóng chuyền trong danh sách.
class CourtCard extends StatelessWidget {
  const CourtCard({
    super.key,
    required this.court,
    required this.onTap,
    this.onFavoriteTap,
    this.distanceText,
  });

  final Court court;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;

  /// Khoảng cách đã định dạng (vd. `1,2 km`), `null` nếu chưa có vị trí.
  final String? distanceText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayedAmenities = court.amenities.take(3).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CourtPlaceholderImage(
                  type: court.type,
                  height: 150,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppTheme.cardRadius),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: CourtTag(
                    label: court.type.label,
                    backgroundColor: Colors.black.withValues(alpha: 0.62),
                    foregroundColor: Colors.white,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: onFavoriteTap,
                      tooltip: AppStrings.tabFavorites,
                      icon: const Icon(
                        Icons.favorite_border_rounded,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          court.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.secondaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RatingStars(
                        ratingAvg: court.ratingAvg,
                        ratingCount: court.ratingCount,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${court.address}, ${court.district}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        CurrencyFormatter.formatPriceRange(
                          court.priceMin,
                          court.priceMax,
                        ),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        AppStrings.perHourSuffix,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (distanceText != null) ...[
                        const Spacer(),
                        const Icon(
                          Icons.near_me_rounded,
                          size: 16,
                          color: AppTheme.secondaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          distanceText!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.secondaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (displayedAmenities.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final amenity in displayedAmenities)
                          CourtTag(label: amenity.label),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
