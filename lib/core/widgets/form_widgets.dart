import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';

/// Segmented control kiểu iOS (Figma › Components › Control/Segmented).
class AppSegmented extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;

  /// `-1` nếu chưa chọn đoạn nào.
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.tertiaryFill,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      vertical: 7,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: i == selectedIndex
                          ? AppColors.elevatedBackground
                          : const Color(0x00FFFFFF),
                      borderRadius: BorderRadius.circular(7),
                      boxShadow: i == selectedIndex
                          ? const [
                              BoxShadow(
                                color: Color(0x1F000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: i == selectedIndex
                          ? AppTextStyles.footnoteEmphasized
                          : AppTextStyles.footnote,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Một hàng nhập liệu "Nhãn | ô nhập" đặt trong `InsetGroup`.
class FormFieldRow extends StatelessWidget {
  const FormFieldRow({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;
  final bool enabled;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(width: 104, child: Text(label, style: AppTextStyles.body)),
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                keyboardType: keyboardType,
                textInputAction: textInputAction,
                obscureText: obscureText,
                autocorrect: !obscureText,
                enableSuggestions: !obscureText,
                autofillHints: autofillHints,
                textCapitalization: textCapitalization,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                style: AppTextStyles.body.copyWith(
                  color: enabled ? AppColors.label : AppColors.secondaryLabel,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  hintText: hintText,
                  hintStyle: AppTextStyles.body.copyWith(
                    color: AppColors.tertiaryLabel,
                  ),
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
