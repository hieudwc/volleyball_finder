import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/widgets/display.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';

/// Màn hình tạm cho các tab chưa triển khai: tiêu đề lớn + trạng thái rỗng.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    this.message = AppStrings.comingSoonTitle,
    this.detail = AppStrings.comingSoonSubtitle,
  });

  final String title;
  final IconData icon;
  final String message;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LargeTitleHeader(title: title),
            Expanded(
              child: EmptyView(
                title: message,
                subtitle: detail,
                icon: icon,
                brandIcon: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
