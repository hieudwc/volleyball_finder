import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/utils/currency_formatter.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';

/// Định dạng ngày giờ/giá của kèo (không cần dữ liệu locale của intl).
abstract final class MatchFormat {
  static String _two(int n) => n.toString().padLeft(2, '0');

  /// "Hôm nay", "Ngày mai" hoặc "T5, 11/12".
  static String day(DateTime d, DateTime now) {
    final day = DateTime(d.year, d.month, d.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return AppStrings.today;
    if (diff == 1) return AppStrings.tomorrow;
    final date = '${_two(d.day)}/${_two(d.month)}';
    return '${AppStrings.weekdays[d.weekday - 1]}, $date';
  }

  /// "19:00".
  static String clock(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// "19:00" từ số phút tính từ 0h.
  static String minutes(int m) => '${_two(m ~/ 60)}:${_two(m % 60)}';

  /// "19:00 – 21:00".
  static String timeRange(DateTime start, DateTime end) =>
      '${clock(start)} – ${clock(end)}';

  /// "Ngày mai · 19:00 – 21:00".
  static String when(MatchPost m, DateTime now) =>
      '${day(m.startAt, now)} · ${timeRange(m.startAt, m.endAt)}';

  /// "1 giờ", "1,5 giờ", "45 phút".
  static String duration(int minutes) {
    if (minutes < 60) return '$minutes ${AppStrings.minutesShort}';
    final h = minutes / 60;
    final text = h == h.roundToDouble()
        ? h.toInt().toString()
        : h.toStringAsFixed(1).replaceAll('.', ',');
    return '$text ${AppStrings.hours}';
  }

  /// "50.000đ/người" hoặc "Chia sau".
  static String price(int pricePerPerson) => pricePerPerson <= 0
      ? AppStrings.freeOrSplit
      : '${CurrencyFormatter.formatVnd(pricePerPerson)}${AppStrings.perPerson}';
}
