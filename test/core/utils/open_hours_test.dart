import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/core/utils/open_hours.dart';

void main() {
  const hours = {
    'mon': '06:00-22:00',
    'tue': '06:00-22:00',
    'wed': '06:00-22:00',
    'thu': '06:00-22:00',
    'fri': '06:00-22:00',
    'sat': '06:00-22:30',
    'sun': '06:00-22:30',
  };
  // 05/12/2026 là thứ Bảy.
  DateTime sat(int h, int m) => DateTime(2026, 12, 5, h, m);

  group('OpenHours.statusAt', () {
    test('trong giờ: đang mở, đến giờ đóng', () {
      final s = OpenHours.statusAt(hours, sat(19, 30))!;
      expect(s.isOpen, isTrue);
      expect(s.until, '22:30');
    });

    test('trước giờ mở: đóng, kèm giờ mở', () {
      final s = OpenHours.statusAt(hours, sat(5, 15))!;
      expect(s.isOpen, isFalse);
      expect(s.opensAt, '06:00');
    });

    test('sau giờ đóng: đóng, không có giờ mở', () {
      final s = OpenHours.statusAt(hours, sat(22, 30))!;
      expect(s.isOpen, isFalse);
      expect(s.opensAt, isNull);
    });

    test('không có dữ liệu hôm nay thì trả null', () {
      expect(OpenHours.statusAt({'mon': '06:00-22:00'}, sat(10, 0)), isNull);
    });
  });

  group('OpenHours.group', () {
    test('gộp các ngày liên tiếp cùng giờ', () {
      final g = OpenHours.group(hours);
      expect(g.map((x) => x.label).toList(), [
        'Thứ 2 – Thứ 6',
        'Thứ 7 – Chủ nhật',
      ]);
      expect(g.first.hours, '06:00 – 22:00');
      expect(g.last.contains('sat'), isTrue);
    });

    test('ngày thiếu dữ liệu tách thành nhóm riêng', () {
      final g = OpenHours.group({'mon': '06:00-22:00', 'wed': '06:00-22:00'});
      expect(g.map((x) => x.hours).toList(), [
        '06:00 – 22:00',
        null,
        '06:00 – 22:00',
        null,
      ]);
    });
  });

  test('dayKeyOf: thứ Bảy là sat', () {
    expect(OpenHours.dayKeyOf(sat(9, 0)), 'sat');
  });
}
