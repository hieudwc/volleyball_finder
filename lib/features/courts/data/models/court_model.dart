import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

/// Chuyển đổi giữa document Firestore `courts/{courtId}` và entity [Court].
///
/// Tên trường khớp mục 6 trong PROJECT_OVERVIEW.md.
abstract final class CourtModel {
  /// Đọc một document. Ném [FormatException] nếu thiếu trường bắt buộc.
  static Court fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw FormatException('Document courts/${doc.id} không có dữ liệu');
    }
    return fromMap(doc.id, data);
  }

  static Court fromMap(String id, Map<String, dynamic> data) {
    final location = data['location'];
    if (location is! GeoPoint) {
      throw FormatException('courts/$id: thiếu hoặc sai kiểu "location"');
    }

    return Court(
      id: id,
      name: _requireString(data, 'name', id),
      address: _requireString(data, 'address', id),
      city: _string(data['city']),
      district: _string(data['district']),
      location: GeoPointData(
        latitude: location.latitude,
        longitude: location.longitude,
      ),
      geohash: _string(data['geohash']),
      type: _enumByName(CourtType.values, data['type'], CourtType.indoor),
      surface: _enumByName(
        CourtSurface.values,
        data['surface'],
        CourtSurface.synthetic,
      ),
      courtCount: _int(data['courtCount'], fallback: 1),
      priceMin: _int(data['priceMin']),
      priceMax: _int(data['priceMax']),
      openHours: _stringMap(data['openHours']),
      amenities: [
        for (final name in _stringList(data['amenities']))
          ?_enumByNameOrNull(CourtAmenity.values, name),
      ],
      phone: _nullableString(data['phone']),
      zalo: _nullableString(data['zalo']),
      photos: _stringList(data['photos']),
      googlePlaceId: _nullableString(data['googlePlaceId']),
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: _int(data['ratingCount']),
      status: _enumByName(
        CourtStatus.values,
        data['status'],
        CourtStatus.active,
      ),
      ownerId: _nullableString(data['ownerId']),
      verifiedAt: _dateTime(data['verifiedAt']),
      createdAt: _dateTime(data['createdAt']) ?? DateTime(1970),
      updatedAt: _dateTime(data['updatedAt']) ?? DateTime(1970),
    );
  }

  /// Dữ liệu ghi lên Firestore (dùng cho tính năng chủ sân/admin sau này).
  static Map<String, dynamic> toFirestore(Court court) => {
    'name': court.name,
    'address': court.address,
    'city': court.city,
    'district': court.district,
    'location': GeoPoint(court.location.latitude, court.location.longitude),
    'geohash': court.geohash,
    'type': court.type.name,
    'surface': court.surface.name,
    'courtCount': court.courtCount,
    'priceMin': court.priceMin,
    'priceMax': court.priceMax,
    'openHours': court.openHours,
    'amenities': [for (final a in court.amenities) a.name],
    'phone': court.phone,
    'zalo': court.zalo,
    'photos': court.photos,
    'googlePlaceId': court.googlePlaceId,
    'ratingAvg': court.ratingAvg,
    'ratingCount': court.ratingCount,
    'status': court.status.name,
    'ownerId': court.ownerId,
    'verifiedAt': court.verifiedAt == null
        ? null
        : Timestamp.fromDate(court.verifiedAt!),
    'createdAt': Timestamp.fromDate(court.createdAt),
    'updatedAt': Timestamp.fromDate(court.updatedAt),
  };

  static String _requireString(
    Map<String, dynamic> data,
    String key,
    String id,
  ) {
    final value = _nullableString(data[key]);
    if (value == null) {
      throw FormatException('courts/$id: thiếu trường "$key"');
    }
    return value;
  }

  static String _string(Object? value) => _nullableString(value) ?? '';

  static String? _nullableString(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int _int(Object? value, {int fallback = 0}) =>
      value is num ? value.toInt() : fallback;

  static List<String> _stringList(Object? value) => value is List
      ? [for (final item in value) ?_nullableString(item)]
      : const [];

  static Map<String, String> _stringMap(Object? value) => value is Map
      ? {
          for (final entry in value.entries)
            if (_nullableString(entry.value) != null)
              entry.key.toString(): _nullableString(entry.value)!,
        }
      : const {};

  static DateTime? _dateTime(Object? value) => switch (value) {
    Timestamp() => value.toDate(),
    DateTime() => value,
    _ => null,
  };

  static T _enumByName<T extends Enum>(
    List<T> values,
    Object? name,
    T fallback,
  ) => _enumByNameOrNull(values, name) ?? fallback;

  static T? _enumByNameOrNull<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
