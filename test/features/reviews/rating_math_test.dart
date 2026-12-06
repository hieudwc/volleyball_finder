import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/features/reviews/domain/rating_math.dart';

void main() {
  group('RatingAggregate.fromCourtData', () {
    test('dùng ratingSum nếu có', () {
      final a = RatingAggregate.fromCourtData({
        'ratingSum': 13,
        'ratingCount': 3,
        'ratingAvg': 4.0,
      });
      expect(a.sum, 13);
      expect(a.count, 3);
    });

    test('sân cũ chưa có ratingSum: suy từ avg × count', () {
      final a = RatingAggregate.fromCourtData({
        'ratingAvg': 4.5,
        'ratingCount': 10,
      });
      expect(a.sum, 45);
      expect(a.count, 10);
    });

    test('sân chưa có điểm', () {
      final a = RatingAggregate.fromCourtData({});
      expect(a.sum, 0);
      expect(a.count, 0);
      expect(a.avg, 0);
    });
  });

  group('apply', () {
    const start = RatingAggregate(sum: 8, count: 2); // 4.0

    test('thêm đánh giá mới', () {
      final a = start.apply(after: 5);
      expect(a.count, 3);
      expect(a.sum, 13);
      expect(a.avg, closeTo(4.333, 0.001));
    });

    test('sửa đánh giá: số lượng giữ nguyên', () {
      final a = start.apply(before: 3, after: 5);
      expect(a.count, 2);
      expect(a.sum, 10);
      expect(a.avg, 5);
    });

    test('xóa đánh giá', () {
      final a = start.apply(before: 3);
      expect(a.count, 1);
      expect(a.sum, 5);
    });

    test('xóa đánh giá cuối cùng → về 0', () {
      final a = const RatingAggregate(sum: 4, count: 1).apply(before: 4);
      expect(a.count, 0);
      expect(a.sum, 0);
      expect(a.avg, 0);
    });

    test('toCourtFields ghi đủ 3 trường', () {
      expect(start.apply(after: 2).toCourtFields(), {
        'ratingSum': 10.0,
        'ratingCount': 3,
        'ratingAvg': 10 / 3,
      });
    });
  });
}
