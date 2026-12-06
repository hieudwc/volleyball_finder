import 'package:volleyball_finder/core/constants/app_strings.dart';

/// Trạng thái mở cửa tại một thời điểm.
class OpenStatus {
  const OpenStatus.open(this.until) : isOpen = true, opensAt = null;
  const OpenStatus.closed({this.opensAt}) : isOpen = false, until = null;

  final bool isOpen;

  /// Giờ đóng cửa hôm nay (khi đang mở), vd. `22:00`.
  final String? until;

  /// Giờ mở cửa hôm nay (khi chưa đến giờ mở), vd. `06:00`.
  final String? opensAt;
}

/// Một nhóm ngày liên tiếp có cùng giờ mở cửa, vd. "Thứ 2 – Thứ 6".
class OpenHoursGroup {
  const OpenHoursGroup({required this.days, required this.hours});

  /// Khóa ngày (`mon`…`sun`), theo thứ tự trong tuần.
  final List<String> days;

  /// Giờ đã định dạng, vd. `06:00 – 22:00`, hoặc `null` nếu không có dữ liệu.
  final String? hours;

  String get label {
    final first = OpenHours.dayLabel(days.first);
    return days.length == 1
        ? first
        : '$first – ${OpenHours.dayLabel(days.last)}';
  }

  bool contains(String dayKey) => days.contains(dayKey);
}

/// Xử lý `openHours` của sân: `{ "mon": "06:00-22:00", ... }`.
abstract final class OpenHours {
  static const dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
  static const _labels = {
    'mon': AppStrings.dayMon,
    'tue': AppStrings.dayTue,
    'wed': AppStrings.dayWed,
    'thu': AppStrings.dayThu,
    'fri': AppStrings.dayFri,
    'sat': AppStrings.daySat,
    'sun': AppStrings.daySun,
  };

  static String dayKeyOf(DateTime time) => dayKeys[time.weekday - 1];

  static String dayLabel(String key) => _labels[key] ?? key;

  /// `06:00-22:00` → `06:00 – 22:00`.
  static String format(String range) => range.replaceAll('-', ' – ');

  /// Trạng thái tại [now]; `null` nếu hôm nay không có dữ liệu giờ mở cửa.
  static OpenStatus? statusAt(Map<String, String> hours, DateTime now) {
    final range = hours[dayKeyOf(now)];
    final parsed = range == null ? null : _parse(range);
    if (parsed == null) return null;
    final (start, end, startText, endText) = parsed;
    final minutes = now.hour * 60 + now.minute;
    if (minutes >= start && minutes < end) return OpenStatus.open(endText);
    if (minutes < start) return OpenStatus.closed(opensAt: startText);
    return const OpenStatus.closed();
  }

  /// Gộp các ngày liên tiếp có cùng giờ (Thứ 2 → Chủ nhật).
  static List<OpenHoursGroup> group(Map<String, String> hours) {
    final groups = <OpenHoursGroup>[];
    for (final key in dayKeys) {
      final value = hours[key] == null ? null : format(hours[key]!);
      if (groups.isNotEmpty && groups.last.hours == value) {
        final last = groups.removeLast();
        groups.add(OpenHoursGroup(days: [...last.days, key], hours: value));
      } else {
        groups.add(OpenHoursGroup(days: [key], hours: value));
      }
    }
    return groups;
  }

  static (int, int, String, String)? _parse(String range) {
    final parts = range.split('-');
    if (parts.length != 2) return null;
    int? toMinutes(String t) {
      final hm = t.trim().split(':');
      if (hm.length != 2) return null;
      final h = int.tryParse(hm[0]);
      final m = int.tryParse(hm[1]);
      if (h == null || m == null) return null;
      return h * 60 + m;
    }

    final start = toMinutes(parts[0]);
    final end = toMinutes(parts[1]);
    if (start == null || end == null) return null;
    return (start, end, parts[0].trim(), parts[1].trim());
  }
}
