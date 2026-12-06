import 'package:flutter/widgets.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';

enum AppButtonStyle { filled, tinted, gray }

enum AppButtonSize { large, medium }

/// Nút kiểu iOS (Figma › Components › Control/Button).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.filled,
    this.size = AppButtonSize.large,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final AppButtonSize size;
  final IconData? icon;

  /// Kéo giãn hết chiều ngang được cấp.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (style) {
      AppButtonStyle.filled => (AppColors.primary, AppColors.onPrimary),
      AppButtonStyle.tinted => (AppColors.primarySoft, AppColors.primary),
      AppButtonStyle.gray => (AppColors.tertiaryFill, AppColors.label),
    };
    final large = size == AppButtonSize.large;
    final textStyle =
        (large ? AppTextStyles.headline : AppTextStyles.subheadlineEmphasized)
            .copyWith(color: fg);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: large ? 20 : 17, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Pressable(
        onTap: onPressed,
        child: Container(
          constraints: BoxConstraints(minHeight: large ? 50 : 34),
          padding: EdgeInsets.symmetric(
            horizontal: large ? 20 : 14,
            vertical: large ? 14 : 8,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(large ? 14 : 10),
          ),
          child: content,
        ),
      ),
    );
  }
}
