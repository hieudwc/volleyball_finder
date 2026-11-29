import 'package:volleyball_finder/core/geo/geo_point.dart';

/// Lý do không lấy được vị trí người dùng.
enum LocationFailure {
  /// Dịch vụ định vị (GPS) trên máy đang tắt.
  serviceDisabled,

  /// Người dùng từ chối quyền (có thể hỏi lại).
  permissionDenied,

  /// Người dùng từ chối vĩnh viễn, phải mở Cài đặt để cấp quyền.
  permissionDeniedForever,

  /// Lỗi khác (hết thời gian chờ, nền tảng không hỗ trợ...).
  unavailable,
}

class LocationException implements Exception {
  const LocationException(this.failure);

  final LocationFailure failure;

  @override
  String toString() => 'LocationException($failure)';
}

/// Lấy vị trí hiện tại của người dùng.
///
/// Tầng presentation chỉ phụ thuộc interface này để dễ mock khi test.
abstract interface class LocationService {
  /// Trả về vị trí hiện tại; xin quyền nếu chưa có.
  ///
  /// Ném [LocationException] khi không lấy được vị trí.
  Future<GeoPointData> getCurrentLocation();

  /// Mở màn hình cài đặt quyền của ứng dụng (khi bị từ chối vĩnh viễn).
  Future<bool> openAppSettings();

  /// Mở cài đặt dịch vụ định vị của máy (khi GPS đang tắt).
  Future<bool> openLocationSettings();
}
