import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';

/// Hiển thị điểm đánh giá sao và tổng số lượt đánh giá.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.ratingAvg,
    required this.ratingCount,
    this.compact = true,
  });

  final double ratingAvg;
  final int ratingCount;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (ratingCount == 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_border_rounded,
            size: compact ? 18 : 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            AppStrings.noReviewsYet,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: compact ? 18 : 22,
          color: const Color(0xFFFFA800),
        ),
        const SizedBox(width: 4),
        Text(
          ratingAvg.toStringAsFixed(1),
          style:
              (compact
                      ? theme.textTheme.bodyMedium
                      : theme.textTheme.titleSmall)
                  ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 4),
        Text(
          compact
              ? '($ratingCount)'
              : '($ratingCount ${AppStrings.reviewsCountSuffix})',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
