import 'dart:math' as math;

import 'package:volleyball_finder/core/geo/geo_point.dart';

/// Tính và định dạng khoảng cách giữa hai tọa độ.
abstract final class DistanceUtils {
  static const double _earthRadiusMeters = 6371000;

  /// Khoảng cách theo đường chim bay (công thức haversine), đơn vị mét.
  static double distanceInMeters(GeoPointData from, GeoPointData to) {
    final lat1 = _toRadians(from.latitude);
    final lat2 = _toRadians(to.latitude);
    final dLat = _toRadians(to.latitude - from.latitude);
    final dLng = _toRadians(to.longitude - from.longitude);

    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLng / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  /// Định dạng khoảng cách kiểu Việt Nam:
  /// - dưới 1 km: `850 m` (làm tròn tới 10 m)
  /// - dưới 10 km: `1,2 km`
  /// - từ 10 km: `12 km`
  static String format(double meters) {
    final roundedMeters = (meters / 10).round() * 10;
    if (roundedMeters < 1000) {
      return '$roundedMeters m';
    }
    final km = meters / 1000;
    if (km < 10) {
      final oneDecimal = (km * 10).round() / 10;
      if (oneDecimal >= 10) return '10 km';
      return '${oneDecimal.toStringAsFixed(1).replaceAll('.', ',')} km';
    }
    return '${km.round()} km';
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;
}
