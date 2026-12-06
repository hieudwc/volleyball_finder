import 'package:flutter/widgets.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';

/// Thang chữ theo Dynamic Type của iOS (Figma › 🎨 Foundations › Kiểu chữ).
///
/// Không chỉ định fontFamily: iOS dùng SF Pro, Android dùng Roboto của hệ
/// thống. Kích thước, độ đậm, chiều cao dòng giữ đúng thiết kế.
abstract final class AppTextStyles {
  static TextStyle _s(
    double size,
    double lineHeight,
    FontWeight weight, {
    double letterSpacing = 0,
  }) => TextStyle(
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    color: AppColors.label,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final largeTitle = _s(34, 41, FontWeight.w700, letterSpacing: 0.37);
  static final title1 = _s(28, 34, FontWeight.w700, letterSpacing: 0.36);
  static final title2 = _s(22, 28, FontWeight.w700, letterSpacing: -0.26);
  static final title3 = _s(20, 25, FontWeight.w600, letterSpacing: -0.45);
  static final headline = _s(17, 22, FontWeight.w600, letterSpacing: -0.43);
  static final body = _s(17, 22, FontWeight.w400, letterSpacing: -0.43);
  static final callout = _s(16, 21, FontWeight.w400, letterSpacing: -0.31);
  static final calloutEmphasized = _s(
    16,
    21,
    FontWeight.w600,
    letterSpacing: -0.31,
  );
  static final subheadline = _s(15, 20, FontWeight.w400, letterSpacing: -0.23);
  static final subheadlineEmphasized = _s(
    15,
    20,
    FontWeight.w600,
    letterSpacing: -0.23,
  );
  static final footnote = _s(13, 18, FontWeight.w400, letterSpacing: -0.08);
  static final footnoteEmphasized = _s(
    13,
    18,
    FontWeight.w600,
    letterSpacing: -0.08,
  );
  static final caption1 = _s(12, 16, FontWeight.w400);
  static final caption1Emphasized = _s(12, 16, FontWeight.w500);
  static final caption2 = _s(11, 13, FontWeight.w400, letterSpacing: 0.06);
  static final tabLabel = _s(10, 12, FontWeight.w500, letterSpacing: 0.1);
}
