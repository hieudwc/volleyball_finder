import 'package:flutter/widgets.dart';

/// Màu ngữ nghĩa theo design system (Figma › 🎨 Foundations › Màu sắc).
///
/// Đặt tên giống iOS (label, grouped background, fill, separator) để code
/// và thiết kế dùng chung một ngôn ngữ. Hiện chỉ có chế độ sáng.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFFFF6B2C);
  static const primarySoft = Color(0x24FF6B2C); // 14%
  static const secondary = Color(0xFF1F3A5F);

  // Label
  static const label = Color(0xFF000000);
  static const secondaryLabel = Color(0x993C3C43); // 60%
  static const tertiaryLabel = Color(0x4D3C3C43); // 30%
  static const onPrimary = Color(0xFFFFFFFF);

  // Background
  static const groupedBackground = Color(0xFFF2F2F7);
  static const secondaryGroupedBackground = Color(0xFFFFFFFF);
  static const elevatedBackground = Color(0xFFFFFFFF);
  static const barMaterial = Color(0xF0F9F9F9); // 94%

  // Fill & separator
  static const tertiaryFill = Color(0x1F767680); // 12%
  static const quaternaryFill = Color(0x14747480); // 8%
  static const separator = Color(0x4A3C3C43); // 29%

  // System
  static const green = Color(0xFF34C759);
  static const red = Color(0xFFFF3B30);
  static const yellow = Color(0xFFFFCC00);
  static const blue = Color(0xFF007AFF);

  // Màu nền ảnh tạm theo loại sân (không phải token giao diện).
  static const imageIndoor = Color(0xFF1F3A5F);
  static const imageOutdoor = Color(0xFF2F7D4F);
  static const imageBeach = Color(0xFFE0782F);
}
