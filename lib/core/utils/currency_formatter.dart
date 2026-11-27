import 'package:intl/intl.dart';

/// Tiện ích định dạng tiền tệ VND theo quy ước (ví dụ: `150.000đ`).
abstract final class CurrencyFormatter {
  static final NumberFormat _vndFormat = NumberFormat('#,##0', 'vi_VN');

  /// Định dạng một số nguyên thành chuỗi `150.000đ`.
  static String formatVnd(int amount) {
    return '${_vndFormat.format(amount).replaceAll(',', '.')}đ';
  }

  /// Định dạng khoảng giá thuê sân theo giờ (ví dụ: `150.000đ - 250.000đ`).
  static String formatPriceRange(int priceMin, int priceMax) {
    if (priceMin == priceMax) {
      return formatVnd(priceMin);
    }
    return '${formatVnd(priceMin)} - ${formatVnd(priceMax)}';
  }
}
