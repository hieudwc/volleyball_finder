import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/utils/name_initials.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';
import 'package:volleyball_finder/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:volleyball_finder/features/reviews/domain/review.dart';
import 'package:volleyball_finder/features/reviews/presentation/widgets/star_rating.dart';

final _dateFormat = DateFormat('dd/MM/yyyy');

/// Ngày hiển thị của đánh giá, vd. "20/11/2026 · đã sửa".
String reviewDateText(Review r) {
  final date = r.updatedAt ?? r.createdAt;
  if (date == null) return '';
  final text = _dateFormat.format(date);
  return r.wasEdited ? '$text · ${AppStrings.reviewEdited}' : text;
}

/// Một đánh giá: ảnh đại diện, tên, sao, ngày, nhận xét.
///
/// [title] thay cho tên người viết (vd. màn "Đánh giá của tôi" hiện tên sân).
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    this.title,
    this.highlight = false,
    this.trailing,
    this.onTap,
  });

  final Review review;
  final String? title;

  /// Viền cam: đánh giá của chính mình.
  final bool highlight;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hidden = review.status == ReviewStatus.hidden;
    final content = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondaryGroupedBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: highlight
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.5))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProfileAvatar(
                initials: nameInitials(title ?? review.userName),
                photoUrl: title == null ? review.userAvatar : null,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? review.userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.subheadlineEmphasized,
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        StarRow(rating: review.rating, size: 12),
                        Text(
                          reviewDateText(review),
                          style: AppTextStyles.caption1.copyWith(
                            color: AppColors.secondaryLabel,
                          ),
                        ),
                        if (hidden)
                          Text(
                            AppStrings.reviewHidden,
                            style: AppTextStyles.caption1.copyWith(
                              color: AppColors.red,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          if (review.comment.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(review.comment, style: AppTextStyles.subheadline),
          ],
        ],
      ),
    );
    return onTap == null
        ? content
        : Pressable(onTap: onTap, pressedOpacity: 0.85, child: content);
  }
}
