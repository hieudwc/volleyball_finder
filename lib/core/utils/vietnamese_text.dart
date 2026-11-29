/// Tiện ích xử lý văn bản tiếng Việt: bỏ dấu để so sánh không phân biệt dấu.
/// Hỗ trợ cả chữ dựng sẵn (NFC) và chữ tổ hợp (NFD).
/// Không phụ thuộc thư viện bên ngoài.
abstract final class VietnameseText {
  // Bảng ánh xạ ký tự có dấu dựng sẵn (NFC) → không dấu (bao gồm đ/Đ → d/D).
  static const _diacriticsMap = {
    'à': 'a',
    'á': 'a',
    'ả': 'a',
    'ã': 'a',
    'ạ': 'a',
    'ă': 'a',
    'ằ': 'a',
    'ắ': 'a',
    'ẳ': 'a',
    'ẵ': 'a',
    'ặ': 'a',
    'â': 'a',
    'ầ': 'a',
    'ấ': 'a',
    'ẩ': 'a',
    'ẫ': 'a',
    'ậ': 'a',
    'è': 'e',
    'é': 'e',
    'ẻ': 'e',
    'ẽ': 'e',
    'ẹ': 'e',
    'ê': 'e',
    'ề': 'e',
    'ế': 'e',
    'ể': 'e',
    'ễ': 'e',
    'ệ': 'e',
    'ì': 'i',
    'í': 'i',
    'ỉ': 'i',
    'ĩ': 'i',
    'ị': 'i',
    'ò': 'o',
    'ó': 'o',
    'ỏ': 'o',
    'õ': 'o',
    'ọ': 'o',
    'ô': 'o',
    'ồ': 'o',
    'ố': 'o',
    'ổ': 'o',
    'ỗ': 'o',
    'ộ': 'o',
    'ơ': 'o',
    'ờ': 'o',
    'ớ': 'o',
    'ở': 'o',
    'ỡ': 'o',
    'ợ': 'o',
    'ù': 'u',
    'ú': 'u',
    'ủ': 'u',
    'ũ': 'u',
    'ụ': 'u',
    'ư': 'u',
    'ừ': 'u',
    'ứ': 'u',
    'ử': 'u',
    'ữ': 'u',
    'ự': 'u',
    'ỳ': 'y',
    'ý': 'y',
    'ỷ': 'y',
    'ỹ': 'y',
    'ỵ': 'y',
    'đ': 'd',
    'À': 'A',
    'Á': 'A',
    'Ả': 'A',
    'Ã': 'A',
    'Ạ': 'A',
    'Ă': 'A',
    'Ằ': 'A',
    'Ắ': 'A',
    'Ẳ': 'A',
    'Ẵ': 'A',
    'Ặ': 'A',
    'Â': 'A',
    'Ầ': 'A',
    'Ấ': 'A',
    'Ẩ': 'A',
    'Ẫ': 'A',
    'Ậ': 'A',
    'È': 'E',
    'É': 'E',
    'Ẻ': 'E',
    'Ẽ': 'E',
    'Ẹ': 'E',
    'Ê': 'E',
    'Ề': 'E',
    'Ế': 'E',
    'Ể': 'E',
    'Ễ': 'E',
    'Ệ': 'E',
    'Ì': 'I',
    'Í': 'I',
    'Ỉ': 'I',
    'Ĩ': 'I',
    'Ị': 'I',
    'Ò': 'O',
    'Ó': 'O',
    'Ỏ': 'O',
    'Õ': 'O',
    'Ọ': 'O',
    'Ô': 'O',
    'Ồ': 'O',
    'Ố': 'O',
    'Ổ': 'O',
    'Ỗ': 'O',
    'Ộ': 'O',
    'Ơ': 'O',
    'Ờ': 'O',
    'Ớ': 'O',
    'Ở': 'O',
    'Ỡ': 'O',
    'Ợ': 'O',
    'Ù': 'U',
    'Ú': 'U',
    'Ủ': 'U',
    'Ũ': 'U',
    'Ụ': 'U',
    'Ư': 'U',
    'Ừ': 'U',
    'Ứ': 'U',
    'Ử': 'U',
    'Ữ': 'U',
    'Ự': 'U',
    'Ỳ': 'Y',
    'Ý': 'Y',
    'Ỷ': 'Y',
    'Ỹ': 'Y',
    'Ỵ': 'Y',
    'Đ': 'D',
  };

  // Dải combining diacritical marks: U+0300–U+036F
  static const int _combiningStart = 0x0300;
  static const int _combiningEnd = 0x036F;

  // Dải combining diacritical marks cho tiếng Việt bổ sung: U+1DC0–U+1DFF
  // và Vietnamese tone marks trong U+0300–U+036F đã được bao phủ ở trên.

  /// Chuyển chuỗi tiếng Việt có dấu về không dấu.
  /// Hỗ trợ cả dạng dựng sẵn (NFC) và dạng tổ hợp (NFD).
  ///
  /// Ví dụ:
  /// - NFC: `removeDiacritics('Cầu Giấy')` → `'Cau Giay'`
  /// - NFD: `removeDiacritics('Ca\u0302\u0300u Gia\u0302\u0301y')` → `'Cau Giay'`
  static String removeDiacritics(String input) {
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final codeUnit = input.codeUnitAt(i);

      // Bỏ qua combining diacritical marks (NFD) trong U+0300–U+036F
      if (codeUnit >= _combiningStart && codeUnit <= _combiningEnd) {
        continue;
      }

      final ch = input[i];
      // Thử map NFC (ký tự dựng sẵn) trước
      final mapped = _diacriticsMap[ch];
      buffer.write(mapped ?? ch);
    }
    return buffer.toString();
  }

  /// Chuẩn hóa chuỗi để tìm kiếm: lowercase + bỏ dấu (hỗ trợ NFC và NFD).
  static String normalize(String input) =>
      removeDiacritics(input).toLowerCase();
}
