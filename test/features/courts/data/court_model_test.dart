import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/features/courts/data/models/court_model.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

void main() {
  /// Dữ liệu giống document do script import ghi lên Firestore.
  Map<String, dynamic> importedDoc() => {
    'name': 'Nhà thi đấu Cầu Giấy',
    'address': 'Số 35 Trần Quý Kiên',
    'city': 'Hà Nội',
    'district': 'Cầu Giấy',
    'location': const GeoPoint(21.0369, 105.7905),
    'geohash': 'w7epxmdkc',
    'type': 'indoor',
    'surface': 'wood',
    'courtCount': 3,
    'priceMin': 200000,
    'priceMax': 300000,
    'openHours': {'mon': '06:00-22:00', 'sun': '06:00-22:30'},
    'amenities': ['lights', 'parking'],
    'phone': '02437912345',
    'zalo': null,
    'photos': <String>[],
    'googlePlaceId': null,
    'ratingAvg': 4.8,
    'ratingCount': 42,
    'status': 'active',
    'createdAt': Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 30)),
  };

  group('CourtModel.fromMap', () {
    test('đọc đúng document do script import tạo', () {
      final court = CourtModel.fromMap('court-hn-01', importedDoc());

      expect(court.id, 'court-hn-01');
      expect(court.name, 'Nhà thi đấu Cầu Giấy');
      expect(
        court.location,
        const GeoPointData(latitude: 21.0369, longitude: 105.7905),
      );
      expect(court.type, CourtType.indoor);
      expect(court.surface, CourtSurface.wood);
      expect(court.amenities, [CourtAmenity.lights, CourtAmenity.parking]);
      expect(court.openHours['sun'], '06:00-22:30');
      expect(court.zalo, isNull);
      expect(court.ratingAvg, 4.8);
      expect(court.updatedAt, DateTime.utc(2026, 11, 30).toLocal());
    });

    test('số nguyên lưu dạng double và trường lạ không làm hỏng dữ liệu', () {
      final court = CourtModel.fromMap('x1', {
        ...importedDoc(),
        'priceMin': 200000.0,
        'ratingAvg': 5, // int thay vì double
        'amenities': ['lights', 'wifi'], // "wifi" chưa hỗ trợ → bỏ qua
        'type': 'unknown', // giá trị lạ → mặc định
        'phone': '  ',
      });

      expect(court.priceMin, 200000);
      expect(court.ratingAvg, 5.0);
      expect(court.amenities, [CourtAmenity.lights]);
      expect(court.type, CourtType.indoor);
      expect(court.phone, isNull);
    });

    test('thiếu tọa độ hoặc tên thì báo FormatException', () {
      expect(
        () => CourtModel.fromMap('x2', {...importedDoc()}..remove('location')),
        throwsFormatException,
      );
      expect(
        () => CourtModel.fromMap('x3', {...importedDoc(), 'name': ''}),
        throwsFormatException,
      );
    });

    test('toFirestore rồi fromMap cho lại cùng một sân', () {
      final court = CourtModel.fromMap('court-hn-01', importedDoc());
      final roundTrip = CourtModel.fromMap(
        court.id,
        CourtModel.toFirestore(court),
      );
      expect(roundTrip, court);
    });
  });

  group('CourtFilter.matches', () {
    final court = CourtModel.fromMap('court-hn-01', importedDoc());

    test('tìm không dấu theo tên, địa chỉ hoặc quận', () {
      expect(const CourtFilter(query: 'cau giay').matches(court), isTrue);
      expect(const CourtFilter(query: 'TRAN QUY').matches(court), isTrue);
      expect(const CourtFilter(query: 'Tây Hồ').matches(court), isFalse);
    });

    test('lọc theo loại sân', () {
      expect(const CourtFilter(type: CourtType.indoor).matches(court), isTrue);
      expect(const CourtFilter(type: CourtType.beach).matches(court), isFalse);
    });
  });
}
