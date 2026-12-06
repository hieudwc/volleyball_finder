import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';
import 'package:volleyball_finder/core/widgets/pressable.dart';

/// Sao + điểm + số đánh giá (Figma › Components › Display/Rating).
class RatingView extends StatelessWidget {
  const RatingView({
    super.key,
    required this.ratingAvg,
    required this.ratingCount,
    this.countSuffix,
  });

  final double ratingAvg;
  final int ratingCount;

  /// Mặc định hiện "(42)"; truyền vd. "đánh giá" để hiện "· 42 đánh giá".
  final String? countSuffix;

  @override
  Widget build(BuildContext context) {
    if (ratingCount == 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.star, size: 13, color: AppColors.tertiaryLabel),
          const SizedBox(width: 3),
          Text(
            AppStrings.noReviewsYet,
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.secondaryLabel,
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(AppIcons.starFill, size: 13, color: AppColors.yellow),
        const SizedBox(width: 3),
        Text(
          ratingAvg.toStringAsFixed(1),
          style: AppTextStyles.footnoteEmphasized,
        ),
        const SizedBox(width: 3),
        Text(
          countSuffix == null
              ? '($ratingCount)'
              : '· $ratingCount $countSuffix',
          style: AppTextStyles.footnote.copyWith(
            color: AppColors.secondaryLabel,
          ),
        ),
      ],
    );
  }
}

/// Nhãn nhỏ (Figma › Components › Display/Tag).
class AppTag extends StatelessWidget {
  const AppTag({super.key, required this.label, this.icon, this.brand = false});

  final String label;
  final IconData? icon;

  /// Nền cam nhạt, chữ cam (dùng cho loại sân ở trang chi tiết).
  final bool brand;

  @override
  Widget build(BuildContext context) {
    final fg = brand ? AppColors.primary : AppColors.secondaryLabel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: brand ? AppColors.primarySoft : AppColors.quaternaryFill,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.caption1Emphasized.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// Nhãn tối mờ đặt trên ảnh (Figma › Components › Display/Badge).
class OverlayBadge extends StatelessWidget {
  const OverlayBadge({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // Nền tối đặc thay cho hiệu ứng làm mờ: mỗi card có một nhãn, blur
    // nhiều lớp rất tốn GPU trên máy yếu khi cuộn hoặc mở bàn phím.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0x9E000000),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: AppColors.onPrimary),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.caption1Emphasized.copyWith(
              color: AppColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Nút tròn trắng mờ đặt trên ảnh/bản đồ (Figma › System/Circle Button).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.label,
    this.size = 36,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Color(0xE6FFFFFF),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: size * 0.53, color: color),
      ),
    );
  }
}

/// Ô trống/chưa có dữ liệu đặt trong vòng tròn màu (dùng cho trạng thái rỗng).
class IconCircle extends StatelessWidget {
  const IconCircle({
    super.key,
    required this.icon,
    this.size = 80,
    this.color = AppColors.primary,
    this.background = AppColors.primarySoft,
  });

  final IconData icon;
  final double size;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.45, color: color),
    );
  }
}

/// Khối xám dùng cho trạng thái đang tải (skeleton).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.tertiaryFill,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Tiêu đề lớn đầu màn hình kèm hành động bên phải (Large Title của iOS).
class LargeTitleHeader extends StatelessWidget {
  const LargeTitleHeader({
    super.key,
    required this.title,
    this.actions = const [],
  });

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Chỉ chừa thanh 44px phía trên khi có nút hành động; không có thì
        // để khoảng nhỏ cho tiêu đề không bị đẩy xuống quá xa.
        if (actions.isEmpty)
          const SizedBox(height: 8)
        else
          SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final a in actions) ...[a, const SizedBox(width: 16)],
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 3, 16, 8),
          child: Text(title, style: AppTextStyles.largeTitle),
        ),
      ],
    );
  }
}

/// Nút chữ/icon trên thanh điều hướng (màu chính, mờ khi nhấn).
class NavBarButton extends StatelessWidget {
  const NavBarButton({
    super.key,
    this.icon,
    this.label,
    required this.onPressed,
    this.tooltip,
  });

  final IconData? icon;
  final String? label;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: tooltip ?? label,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) Icon(icon, size: 22, color: AppColors.primary),
            if (icon != null && label != null) const SizedBox(width: 4),
            if (label != null)
              Text(
                label!,
                style: AppTextStyles.body.copyWith(color: AppColors.primary),
              ),
          ],
        ),
      ),
    );
  }
}
