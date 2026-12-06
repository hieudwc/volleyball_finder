import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';

/// Hàng 5 sao chỉ để xem.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 14});

  /// Số sao (làm tròn).
  final num rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final full = rating.round();
    return Semantics(
      label: '$full/5',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                i <= full ? AppIcons.starFill : AppIcons.star,
                size: size,
                color: i <= full ? AppColors.yellow : AppColors.tertiaryLabel,
              ),
          ],
        ),
      ),
    );
  }
}

/// Chọn số sao: 5 ngôi sao lớn, chạm để chấm.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 40,
  });

  /// 0 = chưa chọn.
  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          Semantics(
            button: true,
            selected: i == value,
            label: '$i sao, ${AppStrings.ratingLabels[i - 1]}',
            child: InkResponse(
              onTap: onChanged == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onChanged!(i);
                    },
              radius: size * 0.7,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  i <= value ? AppIcons.starFill : AppIcons.star,
                  size: size,
                  color: i <= value
                      ? AppColors.yellow
                      : AppColors.tertiaryLabel,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
