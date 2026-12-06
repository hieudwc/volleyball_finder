import 'package:flutter/cupertino.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/app_button.dart';
import 'package:volleyball_finder/core/widgets/centered_scroll_view.dart';
import 'package:volleyball_finder/core/widgets/display.dart';

/// Trạng thái lỗi kèm nút thử lại.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return CenteredScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const IconCircle(
            icon: CupertinoIcons.exclamationmark_triangle,
            size: 72,
            color: AppColors.red,
            background: Color(0x1FFF3B30),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.headline,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            AppButton(
              label: AppStrings.retry,
              onPressed: onRetry,
              style: AppButtonStyle.tinted,
              size: AppButtonSize.medium,
              icon: CupertinoIcons.arrow_clockwise,
            ),
          ],
        ],
      ),
    );
  }
}
