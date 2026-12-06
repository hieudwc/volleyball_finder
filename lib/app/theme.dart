import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_spacing.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';

/// Theme theo design system kiểu iOS (Figma › 🎨 Foundations).
///
/// Widget mới nên dùng trực tiếp [AppColors], [AppTextStyles], [AppSpacing].
/// ThemeData ở đây để các widget Material (TextField, SnackBar...) khớp màu.
abstract final class AppTheme {
  static const Color primaryColor = AppColors.primary;
  static const Color secondaryColor = AppColors.secondary;
  static const Color scaffoldBackgroundColor = AppColors.groupedBackground;
  static const double cardRadius = AppRadius.lg;

  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.secondary,
          surface: AppColors.secondaryGroupedBackground,
          onSurface: AppColors.label,
          onSurfaceVariant: AppColors.secondaryLabel,
          outline: AppColors.separator,
          outlineVariant: AppColors.separator,
          error: AppColors.red,
        );

    final textTheme = TextTheme(
      displaySmall: AppTextStyles.largeTitle,
      headlineMedium: AppTextStyles.title1,
      headlineSmall: AppTextStyles.title2,
      titleLarge: AppTextStyles.title3,
      titleMedium: AppTextStyles.headline,
      titleSmall: AppTextStyles.subheadlineEmphasized,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.subheadline,
      bodySmall: AppTextStyles.footnote,
      labelLarge: AppTextStyles.headline,
      labelMedium: AppTextStyles.caption1Emphasized,
      labelSmall: AppTextStyles.caption2,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.groupedBackground,
      // iOS không có hiệu ứng gợn sóng khi chạm.
      splashFactory: NoSplash.splashFactory,
      highlightColor: AppColors.tertiaryFill,
      dividerColor: AppColors.separator,
      cupertinoOverrideTheme: const CupertinoThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.groupedBackground,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.barMaterial,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.headline,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionHandleColor: AppColors.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xEB1C1C1E),
        contentTextStyle: AppTextStyles.subheadline.copyWith(
          color: AppColors.onPrimary,
        ),
        actionTextColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.secondaryLabel,
        linearTrackColor: AppColors.tertiaryFill,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
