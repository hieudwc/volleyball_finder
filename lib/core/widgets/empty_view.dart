import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/centered_scroll_view.dart';
import 'package:volleyball_finder/core/widgets/display.dart';

/// Trạng thái rỗng (Figma › 1.3 Không có kết quả, 5.3, 4.4...).
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = AppIcons.search,
    this.actionLabel,
    this.onAction,
    this.brandIcon = false,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Vòng tròn icon màu cam nhạt thay vì xám.
  final bool brandIcon;

  @override
  Widget build(BuildContext context) {
    return CenteredScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconCircle(
            icon: icon,
            size: 72,
            color: brandIcon ? AppColors.primary : AppColors.secondaryLabel,
            background: brandIcon
                ? AppColors.primarySoft
                : AppColors.tertiaryFill,
          ),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: AppTextStyles.title3),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.secondaryLabel,
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            AppButton(
              label: actionLabel!,
              onPressed: onAction,
              style: AppButtonStyle.tinted,
              size: AppButtonSize.medium,
            ),
          ],
        ],
      ),
    );
  }
}
