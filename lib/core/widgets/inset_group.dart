import 'package:flutter/widgets.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';

/// Tiêu đề nhóm viết hoa kiểu iOS (Figma › Components › List/Section Header).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: AppTextStyles.footnote.copyWith(
                color: AppColors.secondaryLabel,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Danh sách nhóm bo góc (inset grouped) kiểu iOS.
class InsetGroup extends StatelessWidget {
  const InsetGroup({
    super.key,
    required this.children,
    this.header,
    this.headerTrailing,
    this.dividerInset = 16,
    this.padding,
  });

  final List<Widget> children;
  final String? header;
  final Widget? headerTrailing;

  /// Lề trái của đường kẻ giữa các hàng (57 khi hàng có icon).
  final double dividerInset;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(
          Padding(
            padding: EdgeInsets.only(left: dividerInset),
            child: Container(height: 0.5, color: AppColors.separator),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) SectionHeader(header!, trailing: headerTrailing),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ColoredBox(
            color: AppColors.secondaryGroupedBackground,
            child: Padding(
              padding: padding ?? EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Một hàng trong [InsetGroup] (Figma › Components › List/Row).
class ListRowTile extends StatelessWidget {
  const ListRowTile({
    super.key,
    required this.title,
    this.value,
    this.icon,
    this.onTap,
    this.showChevron = false,
    this.emphasized = false,
    this.titleColor,
  });

  final String title;
  final String? value;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool showChevron;

  /// In đậm cả hàng (vd. ngày hôm nay trong giờ mở cửa).
  final bool emphasized;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final titleStyle =
        (emphasized ? AppTextStyles.headline : AppTextStyles.body).copyWith(
          color: titleColor,
        );
    final valueStyle =
        (emphasized ? AppTextStyles.headline : AppTextStyles.body).copyWith(
          color: AppColors.secondaryLabel,
        );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 29,
                  height: 29,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 17, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
              ],
              // Tiêu đề rộng theo nội dung nhưng tối đa 60% để không làm
              // tràn hàng khi cỡ chữ lớn; giá trị dùng phần còn lại.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.6,
                ),
                child: Text(title, style: titleStyle),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value ?? '',
                  style: valueStyle,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showChevron) ...[
                const SizedBox(width: 6),
                const Icon(
                  AppIcons.chevronRight,
                  size: 15,
                  color: AppColors.tertiaryLabel,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return onTap == null ? row : Pressable(onTap: onTap, child: row);
  }
}
