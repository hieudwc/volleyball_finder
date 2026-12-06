/// Chữ viết tắt từ tên (2 chữ cuối, hợp với tên tiếng Việt):
/// "Nguyễn Đức Hiếu" → "ĐH", "minh" → "M", rỗng → "?".
String nameInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts[parts.length - 2][0] + parts.last[0]).toUpperCase();
}
