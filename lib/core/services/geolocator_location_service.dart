import 'package:geolocator/geolocator.dart';
import 'package:volleyball_finder/core/geo/geo_point.dart';
import 'package:volleyball_finder/core/services/location_service.dart';

/// Cài đặt [LocationService] bằng plugin `geolocator`.
class GeolocatorLocationService implements LocationService {
  static const _timeLimit = Duration(seconds: 15);

  @override
  Future<GeoPointData> getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationException(LocationFailure.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          throw const LocationException(LocationFailure.permissionDenied);
        case LocationPermission.deniedForever:
          throw const LocationException(
            LocationFailure.permissionDeniedForever,
          );
        case LocationPermission.whileInUse:
        case LocationPermission.always:
        case LocationPermission.unableToDetermine:
          break;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _timeLimit,
        ),
      );
      return GeoPointData(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on LocationException {
      rethrow;
    } catch (_) {
      // Hết thời gian chờ, nền tảng không hỗ trợ, plugin chưa sẵn sàng...
      throw const LocationException(LocationFailure.unavailable);
    }
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
