import 'package:flutter/material.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

/// Ảnh placeholder dùng màu nền và icon theo loại sân (không dùng ảnh bên ngoài).
class CourtPlaceholderImage extends StatelessWidget {
  const CourtPlaceholderImage({
    super.key,
    required this.type,
    this.height = 160,
    this.borderRadius,
  });

  final CourtType type;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final (Color startColor, Color endColor, IconData icon) = switch (type) {
      CourtType.indoor => (
          const Color(0xFF1F3A5F),
          const Color(0xFF2F5585),
          Icons.sports_volleyball_rounded,
        ),
      CourtType.outdoor => (
          const Color(0xFF2E7D32),
          const Color(0xFF4CAF50),
          Icons.wb_sunny_outlined,
        ),
      CourtType.beach => (
          const Color(0xFFE67E22),
          const Color(0xFFF39C12),
          Icons.beach_access_rounded,
        ),
    };

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [startColor, endColor],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: -18,
              child: Icon(
                icon,
                size: 112,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            Center(
              child: Icon(
                icon,
                size: 52,
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
