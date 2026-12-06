import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';

/// Repository giả lập dữ liệu sân bóng chuyền tại Hà Nội cho giai đoạn phát triển.
class FakeCourtRepository implements CourtRepository {
  FakeCourtRepository({
    this.simulatedDelay = const Duration(milliseconds: 500),
  });

  final Duration simulatedDelay;

  static final DateTime _baseDate = DateTime(2026, 1, 15);

  /// Dữ liệu mẫu (cũng dùng để sinh file CSV mẫu cho script import).
  static List<Court> get sampleCourts => List.unmodifiable(_sampleCourts);

  static final List<Court> _sampleCourts = [
    Court(
      id: 'court-hn-01',
      name: 'Nhà thi đấu Cầu Giấy',
      address: 'Số 35 Trần Quý Kiên, Dịch Vọng',
      city: 'Hà Nội',
      district: 'Cầu Giấy',
      location: const GeoPointData(latitude: 21.0369, longitude: 105.7905),
      geohash: 'w7er0z',
      type: CourtType.indoor,
      surface: CourtSurface.wood,
      courtCount: 3,
      priceMin: 200000,
      priceMax: 300000,
      openHours: const {
        'mon': '06:00-22:00',
        'tue': '06:00-22:00',
        'wed': '06:00-22:00',
        'thu': '06:00-22:00',
        'fri': '06:00-22:00',
        'sat': '06:00-22:30',
        'sun': '06:00-22:30',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.locker,
        CourtAmenity.shower,
        CourtAmenity.drinks,
      ],
      phone: '02437912345',
      zalo: '0912345678',
      ratingAvg: 4.8,
      ratingCount: 42,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-02',
      name: 'Sân bóng chuyền ĐH Bách Khoa Hà Nội',
      address: 'Số 1 Đại Cồ Việt, Bách Khoa',
      city: 'Hà Nội',
      district: 'Hai Bà Trưng',
      location: const GeoPointData(latitude: 21.0046, longitude: 105.8431),
      geohash: 'w7er25',
      type: CourtType.indoor,
      surface: CourtSurface.synthetic,
      courtCount: 2,
      priceMin: 150000,
      priceMax: 220000,
      openHours: const {
        'mon': '05:30-21:30',
        'tue': '05:30-21:30',
        'wed': '05:30-21:30',
        'thu': '05:30-21:30',
        'fri': '05:30-21:30',
        'sat': '06:00-22:00',
        'sun': '06:00-22:00',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.drinks,
      ],
      phone: '0987654321',
      ratingAvg: 4.6,
      ratingCount: 35,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-03',
      name: 'Sân bóng chuyền Công viên Thống Nhất',
      address: '354A Lê Duẩn, Phương Liên',
      city: 'Hà Nội',
      district: 'Đống Đa',
      location: const GeoPointData(latitude: 21.0119, longitude: 105.8407),
      geohash: 'w7er2h',
      type: CourtType.outdoor,
      surface: CourtSurface.concrete,
      courtCount: 2,
      priceMin: 80000,
      priceMax: 120000,
      openHours: const {
        'mon': '05:00-21:00',
        'tue': '05:00-21:00',
        'wed': '05:00-21:00',
        'thu': '05:00-21:00',
        'fri': '05:00-21:00',
        'sat': '05:00-21:30',
        'sun': '05:00-21:30',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.drinks,
      ],
      phone: '0904112233',
      ratingAvg: 4.3,
      ratingCount: 28,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-04',
      name: 'Nhà thi đấu Trịnh Hoài Đức',
      address: '12 Trịnh Hoài Đức, Cát Linh',
      city: 'Hà Nội',
      district: 'Đống Đa',
      location: const GeoPointData(latitude: 21.0298, longitude: 105.8315),
      geohash: 'w7er2m',
      type: CourtType.indoor,
      surface: CourtSurface.wood,
      courtCount: 2,
      priceMin: 250000,
      priceMax: 350000,
      openHours: const {
        'mon': '06:00-22:00',
        'tue': '06:00-22:00',
        'wed': '06:00-22:00',
        'thu': '06:00-22:00',
        'fri': '06:00-22:00',
        'sat': '06:00-22:00',
        'sun': '06:00-22:00',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.locker,
        CourtAmenity.shower,
      ],
      phone: '02438234567',
      ratingAvg: 4.7,
      ratingCount: 19,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-05',
      name: 'Sân bóng chuyền bãi biển Mỹ Đình',
      address: 'Đường Lê Đức Thọ, Mỹ Đình 1',
      city: 'Hà Nội',
      district: 'Nam Từ Liêm',
      location: const GeoPointData(latitude: 21.0205, longitude: 105.7641),
      geohash: 'w7er07',
      type: CourtType.beach,
      surface: CourtSurface.sand,
      courtCount: 4,
      priceMin: 180000,
      priceMax: 260000,
      openHours: const {
        'mon': '06:00-22:00',
        'tue': '06:00-22:00',
        'wed': '06:00-22:00',
        'thu': '06:00-22:00',
        'fri': '06:00-22:00',
        'sat': '06:00-23:00',
        'sun': '06:00-23:00',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.shower,
        CourtAmenity.drinks,
      ],
      phone: '0978123456',
      zalo: '0978123456',
      ratingAvg: 4.9,
      ratingCount: 51,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-06',
      name: 'Sân bóng chuyền ĐH Sư Phạm Hà Nội',
      address: '136 Xuân Thủy, Dịch Vọng Hậu',
      city: 'Hà Nội',
      district: 'Cầu Giấy',
      location: const GeoPointData(latitude: 21.0375, longitude: 105.7834),
      geohash: 'w7er0x',
      type: CourtType.outdoor,
      surface: CourtSurface.synthetic,
      courtCount: 3,
      priceMin: 100000,
      priceMax: 150000,
      openHours: const {
        'mon': '05:30-21:30',
        'tue': '05:30-21:30',
        'wed': '05:30-21:30',
        'thu': '05:30-21:30',
        'fri': '05:30-21:30',
        'sat': '05:30-22:00',
        'sun': '05:30-22:00',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.drinks,
      ],
      phone: '0915223344',
      ratingAvg: 4.5,
      ratingCount: 24,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-07',
      name: 'Nhà thi đấu Thanh Xuân',
      address: '166 Khuất Duy Tiến, Nhân Chính',
      city: 'Hà Nội',
      district: 'Thanh Xuân',
      location: const GeoPointData(latitude: 20.9964, longitude: 105.7998),
      geohash: 'w7eppn',
      type: CourtType.indoor,
      surface: CourtSurface.wood,
      courtCount: 2,
      priceMin: 220000,
      priceMax: 320000,
      openHours: const {
        'mon': '06:00-22:00',
        'tue': '06:00-22:00',
        'wed': '06:00-22:00',
        'thu': '06:00-22:00',
        'fri': '06:00-22:00',
        'sat': '06:00-22:30',
        'sun': '06:00-22:30',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.locker,
        CourtAmenity.drinks,
      ],
      phone: '02435586677',
      ratingAvg: 4.4,
      ratingCount: 16,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-08',
      name: 'Sân bóng chuyền Công viên Hòa Bình',
      address: 'Đường Phạm Văn Đồng, Xuân Đỉnh',
      city: 'Hà Nội',
      district: 'Bắc Từ Liêm',
      location: const GeoPointData(latitude: 21.0641, longitude: 105.7875),
      geohash: 'w7er4b',
      type: CourtType.outdoor,
      surface: CourtSurface.concrete,
      courtCount: 2,
      priceMin: 70000,
      priceMax: 100000,
      openHours: const {
        'mon': '05:00-21:00',
        'tue': '05:00-21:00',
        'wed': '05:00-21:00',
        'thu': '05:00-21:00',
        'fri': '05:00-21:00',
        'sat': '05:00-21:30',
        'sun': '05:00-21:30',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.drinks,
      ],
      phone: '0966889900',
      ratingAvg: 4.2,
      ratingCount: 14,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-09',
      name: 'Sân bóng chuyền cát Tây Hồ',
      address: '614 Lạc Long Quân, Nhật Tân',
      city: 'Hà Nội',
      district: 'Tây Hồ',
      location: const GeoPointData(latitude: 21.0764, longitude: 105.8141),
      geohash: 'w7er5m',
      type: CourtType.beach,
      surface: CourtSurface.sand,
      courtCount: 2,
      priceMin: 160000,
      priceMax: 240000,
      openHours: const {
        'mon': '06:00-21:30',
        'tue': '06:00-21:30',
        'wed': '06:00-21:30',
        'thu': '06:00-21:30',
        'fri': '06:00-21:30',
        'sat': '06:00-22:30',
        'sun': '06:00-22:30',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.shower,
        CourtAmenity.drinks,
      ],
      phone: '0936778899',
      ratingAvg: 4.7,
      ratingCount: 31,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
    Court(
      id: 'court-hn-10',
      name: 'Nhà thi đấu Hoàng Mai',
      address: '104 Nguyễn An Ninh, Tương Mai',
      city: 'Hà Nội',
      district: 'Hoàng Mai',
      location: const GeoPointData(latitude: 20.9905, longitude: 105.8477),
      geohash: 'w7epq9',
      type: CourtType.indoor,
      surface: CourtSurface.synthetic,
      courtCount: 2,
      priceMin: 160000,
      priceMax: 220000,
      openHours: const {
        'mon': '06:00-22:00',
        'tue': '06:00-22:00',
        'wed': '06:00-22:00',
        'thu': '06:00-22:00',
        'fri': '06:00-22:00',
        'sat': '06:00-22:00',
        'sun': '06:00-22:00',
      },
      amenities: const [
        CourtAmenity.lights,
        CourtAmenity.parking,
        CourtAmenity.wc,
        CourtAmenity.locker,
      ],
      phone: '0945667788',
      ratingAvg: 4.5,
      ratingCount: 21,
      createdAt: _baseDate,
      updatedAt: _baseDate,
    ),
  ];

  /// Điểm đánh giá đã thay đổi trong phiên chạy (do FakeReviewRepository).
  final Map<String, ({double avg, int count})> _ratings = {};

  /// Ghi điểm mới của sân (gọi khi có đánh giá được thêm/sửa/xóa).
  void setRating(String courtId, {required double avg, required int count}) {
    _ratings[courtId] = (avg: avg, count: count);
  }

  /// Sân mẫu theo [id], đã áp điểm mới nếu có; dùng đồng bộ, không trễ.
  Court? courtNow(String id) {
    for (final court in _sampleCourts) {
      if (court.id == id) return _apply(court);
    }
    return null;
  }

  Court _apply(Court court) {
    final r = _ratings[court.id];
    return r == null
        ? court
        : court.withRating(ratingAvg: r.avg, ratingCount: r.count);
  }

  @override
  Future<List<Court>> getCourts({
    CourtFilter filter = const CourtFilter(),
  }) async {
    await Future<void>.delayed(simulatedDelay);

    return _sampleCourts
        .where(filter.matches)
        .map(_apply)
        .toList(growable: false);
  }

  @override
  Future<Court?> getCourtById(String id) async {
    await Future<void>.delayed(simulatedDelay);
    return courtNow(id);
  }

  @override
  Future<List<Court>> getCourtsByIds(List<String> ids) async {
    await Future<void>.delayed(simulatedDelay);
    return [for (final id in ids) ?courtNow(id)];
  }
}
