import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';

/// Ô tìm kiếm kiểu iOS (Figma › Components › Input/Search Field).
///
/// [floating]: dạng viên thuốc nổi trên bản đồ (Map/Search Bar).
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onClear,
    this.floating = false,
    this.trailing,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool floating;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final radius = floating ? 24.0 : 10.0;
    return Container(
      height: floating ? 48 : 36,
      padding: EdgeInsets.only(
        left: floating ? 14 : 8,
        right: floating ? 6 : 6,
      ),
      decoration: BoxDecoration(
        color: floating ? AppColors.elevatedBackground : AppColors.tertiaryFill,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: floating
            ? const [
                BoxShadow(
                  color: Color(0x24000000),
                  blurRadius: 14,
                  offset: Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.search,
            size: floating ? 19 : 17,
            color: AppColors.secondaryLabel,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.secondaryLabel,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  controller.clear();
                  onClear?.call();
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    AppIcons.clear,
                    size: 18,
                    color: AppColors.tertiaryLabel,
                  ),
                ),
              );
            },
          ),
          if (trailing != null) ...[const SizedBox(width: 4), trailing!],
        ],
      ),
    );
  }
}
