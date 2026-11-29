import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/core/config/map_tile_config.dart';

void main() {
  group('MapTileConfig.forKey', () {
    test('không có key thì dùng OpenStreetMap, không có dự phòng', () {
      final config = MapTileConfig.forKey('  ');
      expect(config.urlTemplate, contains('tile.openstreetmap.org'));
      expect(config.fallbackUrl, isNull);
      expect(config.usesMapTiler, isFalse);
      expect(config.attribution, contains('OpenStreetMap'));
    });

    test('có key thì dùng MapTiler kèm key, OSM làm dự phòng', () {
      final config = MapTileConfig.forKey('abc123');
      expect(config.urlTemplate, startsWith('https://api.maptiler.com/'));
      expect(config.urlTemplate, endsWith('?key=abc123'));
      expect(config.urlTemplate, contains('{r}'));
      expect(config.fallbackUrl, contains('tile.openstreetmap.org'));
      expect(config.supportsRetina, isTrue);
      expect(config.attribution, contains('MapTiler'));
      expect(config.attribution, contains('OpenStreetMap'));
    });
  });
}
