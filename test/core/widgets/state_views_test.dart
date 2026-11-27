import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/core/widgets/empty_view.dart';
import 'package:volleyball_finder/core/widgets/error_view.dart';

/// Giả lập vùng hiển thị thấp khi bàn phím mở: [height] px cho view.
Widget _wrap(Widget child, {double height = 140}) {
  return MaterialApp(
    home: Scaffold(
      body: Column(
        children: [SizedBox(height: height, child: child)],
      ),
    ),
  );
}

void main() {
  group('Không overflow khi vùng hiển thị thấp (bàn phím mở)', () {
    testWidgets('EmptyView có nút hành động', (tester) async {
      await tester.pumpWidget(
        _wrap(
          EmptyView(
            title: 'Không tìm thấy sân phù hợp',
            subtitle: 'Thử đổi từ khóa tìm kiếm hoặc bỏ bớt bộ lọc nhé.',
            actionLabel: 'Xóa bộ lọc',
            onAction: () {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Xóa bộ lọc'), findsOneWidget);
    });

    testWidgets('ErrorView có nút thử lại', (tester) async {
      await tester.pumpWidget(
        _wrap(
          ErrorView(message: 'Không thể tải danh sách sân', onRetry: () {}),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('EmptyView vẫn căn giữa khi đủ chỗ', (tester) async {
      await tester.pumpWidget(
        _wrap(const EmptyView(title: 'Trống'), height: 600),
      );

      final titleCenter = tester.getCenter(find.text('Trống'));
      expect(titleCenter.dy, greaterThan(200));
      expect(tester.takeException(), isNull);
    });
  });
}
