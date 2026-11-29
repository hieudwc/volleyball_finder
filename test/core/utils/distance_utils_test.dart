import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/core/geo/geo_point.dart';
import 'package:volleyball_finder/core/utils/distance_utils.dart';

void main() {
  group('DistanceUtils.distanceInMeters', () {
    test('cùng một điểm thì bằng 0', () {
      const point = GeoPointData(latitude: 21.0285, longitude: 105.8542);
      expect(DistanceUtils.distanceInMeters(point, point), 0);
    });

    test('Hồ Gươm → Cầu Giấy khoảng 6,6 km', () {
      const hoGuom = GeoPointData(latitude: 21.0285, longitude: 105.8542);
      const cauGiay = GeoPointData(latitude: 21.0369, longitude: 105.7905);
      final meters = DistanceUtils.distanceInMeters(hoGuom, cauGiay);
      expect(meters, closeTo(6680, 150));
    });

    test('Hà Nội → TP.HCM khoảng 1.140 km', () {
      const hanoi = GeoPointData(latitude: 21.0285, longitude: 105.8542);
      const hcm = GeoPointData(latitude: 10.7769, longitude: 106.7009);
      final km = DistanceUtils.distanceInMeters(hanoi, hcm) / 1000;
      expect(km, closeTo(1140, 15));
    });
  });

  group('DistanceUtils.format', () {
    test('dưới 1 km hiển thị mét, làm tròn tới 10 m', () {
      expect(DistanceUtils.format(0), '0 m');
      expect(DistanceUtils.format(84), '80 m');
      expect(DistanceUtils.format(856), '860 m');
    });

    test('gần 1 km thì chuyển sang km', () {
      expect(DistanceUtils.format(996), '1,0 km');
    });

    test('dưới 10 km hiển thị 1 chữ số thập phân với dấu phẩy', () {
      expect(DistanceUtils.format(1234), '1,2 km');
      expect(DistanceUtils.format(9940), '9,9 km');
    });

    test('từ 10 km hiển thị số nguyên', () {
      expect(DistanceUtils.format(9960), '10 km');
      expect(DistanceUtils.format(12600), '13 km');
    });
  });
}
