import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/presentation/widgets/court_ui.dart';

/// Ảnh tạm của sân: nền màu theo loại sân + icon bóng chuyền
/// (thay bằng ảnh thật khi có `photos`).
class CourtPlaceholderImage extends StatelessWidget {
  const CourtPlaceholderImage({
    super.key,
    required this.type,
    this.height = 168,
    this.markSize = 44,
  });

  final CourtType type;
  final double height;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ColoredBox(
        color: type.imageColor,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Icon(
                AppIcons.courts,
                size: height * 0.9,
                color: AppColors.onPrimary.withValues(alpha: 0.14),
              ),
            ),
            Center(
              child: Icon(
                AppIcons.courts,
                size: markSize,
                color: AppColors.onPrimary.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
