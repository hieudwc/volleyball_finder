/// Cấu hình nguồn tile cho bản đồ `flutter_map`.
///
/// Key MapTiler truyền lúc chạy/build, không ghi vào code:
/// `flutter run --dart-define=MAPTILER_KEY=<key>`
///
/// - Có key: dùng MapTiler Streets, `tile.openstreetmap.org` làm dự phòng.
/// - Không có key: dùng thẳng `tile.openstreetmap.org` (một số mạng/DNS ở
///   Việt Nam không phân giải được tên miền này).
class MapTileConfig {
  const MapTileConfig._({
    required this.urlTemplate,
    required this.attribution,
    required this.attributionUrl,
    this.fallbackUrl,
    this.supportsRetina = false,
  });

  factory MapTileConfig.fromEnvironment() => MapTileConfig.forKey(_mapTilerKey);

  /// Tạo cấu hình theo [mapTilerKey] (tách riêng để dễ test).
  factory MapTileConfig.forKey(String mapTilerKey) {
    final key = mapTilerKey.trim();
    if (key.isEmpty) {
      return const MapTileConfig._(
        urlTemplate: _osmUrl,
        attribution: 'OpenStreetMap contributors',
        attributionUrl: 'https://www.openstreetmap.org/copyright',
      );
    }
    return MapTileConfig._(
      urlTemplate:
          'https://api.maptiler.com/maps/streets-v2/256/{z}/{x}/{y}{r}.png'
          '?key=$key',
      attribution: 'MapTiler © OpenStreetMap contributors',
      attributionUrl: 'https://www.maptiler.com/copyright/',
      fallbackUrl: _osmUrl,
      supportsRetina: true,
    );
  }

  static const _mapTilerKey = String.fromEnvironment('MAPTILER_KEY');
  static const _osmUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  final String urlTemplate;
  final String? fallbackUrl;

  /// URL có `{r}`: thay bằng `@2x` trên màn hình mật độ cao.
  final bool supportsRetina;

  /// Dòng ghi nguồn bắt buộc (flutter_map tự thêm "©" ở đầu).
  final String attribution;
  final String attributionUrl;

  bool get usesMapTiler => fallbackUrl != null;
}
