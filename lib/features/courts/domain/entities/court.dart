import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/geo/geo_point.dart';
import 'package:volleyball_finder/core/utils/vietnamese_text.dart';

export 'package:volleyball_finder/core/geo/geo_point.dart';

/// Loại hình sân bóng chuyền.
enum CourtType {
  indoor,
  outdoor,
  beach;

  String get label => switch (this) {
    CourtType.indoor => AppStrings.filterIndoor,
    CourtType.outdoor => AppStrings.filterOutdoor,
    CourtType.beach => AppStrings.filterBeach,
  };
}

/// Chất liệu mặt sân.
enum CourtSurface {
  wood,
  concrete,
  sand,
  synthetic;

  String get label => switch (this) {
    CourtSurface.wood => AppStrings.surfaceWood,
    CourtSurface.concrete => AppStrings.surfaceConcrete,
    CourtSurface.sand => AppStrings.surfaceSand,
    CourtSurface.synthetic => AppStrings.surfaceSynthetic,
  };
}

/// Tiện ích đi kèm tại sân.
enum CourtAmenity {
  lights,
  parking,
  wc,
  locker,
  shower,
  drinks;

  String get label => switch (this) {
    CourtAmenity.lights => AppStrings.amenityLights,
    CourtAmenity.parking => AppStrings.amenityParking,
    CourtAmenity.wc => AppStrings.amenityWc,
    CourtAmenity.locker => AppStrings.amenityLocker,
    CourtAmenity.shower => AppStrings.amenityShower,
    CourtAmenity.drinks => AppStrings.amenityDrinks,
  };
}

/// Trạng thái hoạt động của sân.
enum CourtStatus { active, pending, closed }

/// Entity đại diện cho một sân bóng chuyền trong tầng Domain.
class Court extends Equatable {
  const Court({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.district,
    required this.location,
    required this.geohash,
    required this.type,
    required this.surface,
    required this.courtCount,
    required this.priceMin,
    required this.priceMax,
    required this.openHours,
    required this.amenities,
    this.phone,
    this.zalo,
    this.photos = const [],
    this.googlePlaceId,
    this.ratingAvg = 0.0,
    this.ratingCount = 0,
    this.status = CourtStatus.active,
    this.ownerId,
    this.verifiedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final String district;
  final GeoPointData location;
  final String geohash;
  final CourtType type;
  final CourtSurface surface;
  final int courtCount;
  final int priceMin;
  final int priceMax;
  final Map<String, String> openHours;
  final List<CourtAmenity> amenities;
  final String? phone;
  final String? zalo;
  final List<String> photos;
  final String? googlePlaceId;
  final double ratingAvg;
  final int ratingCount;
  final CourtStatus status;
  final String? ownerId;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Bản sao với điểm đánh giá mới (sau khi có người viết/sửa/xóa đánh giá).
  Court withRating({required double ratingAvg, required int ratingCount}) {
    return Court(
      id: id,
      name: name,
      address: address,
      city: city,
      district: district,
      location: location,
      geohash: geohash,
      type: type,
      surface: surface,
      courtCount: courtCount,
      priceMin: priceMin,
      priceMax: priceMax,
      openHours: openHours,
      amenities: amenities,
      phone: phone,
      zalo: zalo,
      photos: photos,
      googlePlaceId: googlePlaceId,
      ratingAvg: ratingAvg,
      ratingCount: ratingCount,
      status: status,
      ownerId: ownerId,
      verifiedAt: verifiedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    address,
    city,
    district,
    location,
    geohash,
    type,
    surface,
    courtCount,
    priceMin,
    priceMax,
    openHours,
    amenities,
    phone,
    zalo,
    photos,
    googlePlaceId,
    ratingAvg,
    ratingCount,
    status,
    ownerId,
    verifiedAt,
    createdAt,
    updatedAt,
  ];
}

/// Bộ lọc tìm kiếm danh sách sân.
class CourtFilter extends Equatable {
  const CourtFilter({this.query = '', this.type});

  final String query;
  final CourtType? type;

  CourtFilter copyWith({
    String? query,
    CourtType? type,
    bool clearType = false,
  }) {
    return CourtFilter(
      query: query ?? this.query,
      type: clearType ? null : (type ?? this.type),
    );
  }

  bool get hasActiveFilter => query.trim().isNotEmpty || type != null;

  /// Sân có khớp bộ lọc không: đúng loại sân và tên/địa chỉ/quận chứa từ
  /// khóa (không phân biệt hoa thường và dấu tiếng Việt).
  bool matches(Court court) {
    if (type != null && court.type != type) return false;
    final normalizedQuery = VietnameseText.normalize(query.trim());
    if (normalizedQuery.isEmpty) return true;
    return [
      court.name,
      court.address,
      court.district,
    ].any((text) => VietnameseText.normalize(text).contains(normalizedQuery));
  }

  @override
  List<Object?> get props => [query, type];
}
