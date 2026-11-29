import 'package:url_launcher/url_launcher.dart';
import 'package:volleyball_finder/core/geo/geo_point.dart';

/// Mở ứng dụng/trang bên ngoài (Google Maps, trang web...).
abstract final class ExternalLauncher {
  /// Mở Google Maps chỉ đường tới [destination]. Trả về `false` nếu không mở được.
  static Future<bool> openDirections(GeoPointData destination) {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${destination.latitude},${destination.longitude}',
    });
    return _open(uri);
  }

  static Future<bool> openWebPage(String url) => _open(Uri.parse(url));

  static Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
