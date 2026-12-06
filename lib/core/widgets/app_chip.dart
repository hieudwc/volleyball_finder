import 'package:flutter/widgets.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';

/// Chip lọc dạng viên thuốc (Figma › Components › Control/Chip).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.icon,
    this.leading,
    this.elevated = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Thay cho [icon] khi cần widget riêng (vd. vòng xoay đang tải).
  final Widget? leading;

  /// Nền trắng có bóng đổ, dùng khi chip nằm trên bản đồ.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onPrimary : AppColors.label;
    final bg = selected
        ? AppColors.primary
        : (elevated ? AppColors.elevatedBackground : AppColors.tertiaryFill);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          boxShadow: elevated
              ? const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 6),
            ] else if (icon != null) ...[
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style:
                  (selected
                          ? AppTextStyles.subheadlineEmphasized
                          : AppTextStyles.subheadline)
                      .copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
