import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/core/utils/distance_utils.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

enum CourtListStatus { initial, loading, success, failure }

class CourtListState extends Equatable {
  const CourtListState({
    this.status = CourtListStatus.initial,
    this.courts = const [],
    this.filter = const CourtFilter(),
    this.errorMessage,
    this.userLocation,
    this.sortByDistance = false,
    this.isLocating = false,
    this.locationFailure,
  });

  final CourtListStatus status;

  /// Kết quả từ repository (theo thứ tự repository trả về).
  final List<Court> courts;
  final CourtFilter filter;
  final String? errorMessage;

  /// Vị trí hiện tại của người dùng, `null` nếu chưa có hoặc không có quyền.
  final GeoPointData? userLocation;

  /// Chip "Gần tôi" đang bật: sắp xếp theo khoảng cách tăng dần.
  final bool sortByDistance;

  /// Đang lấy vị trí theo yêu cầu của người dùng.
  final bool isLocating;

  /// Lỗi định vị gần nhất do người dùng yêu cầu (để UI hiện SnackBar).
  final LocationFailure? locationFailure;

  /// Danh sách sân để hiển thị, đã sắp xếp theo khoảng cách nếu bật "Gần tôi".
  List<Court> get visibleCourts {
    final location = userLocation;
    if (!sortByDistance || location == null) return courts;
    final sorted = [...courts];
    sorted.sort(
      (a, b) => DistanceUtils.distanceInMeters(
        location,
        a.location,
      ).compareTo(DistanceUtils.distanceInMeters(location, b.location)),
    );
    return sorted;
  }

  /// Khoảng cách (mét) từ người dùng tới [court], `null` nếu chưa có vị trí.
  double? distanceTo(Court court) {
    final location = userLocation;
    if (location == null) return null;
    return DistanceUtils.distanceInMeters(location, court.location);
  }

  CourtListState copyWith({
    CourtListStatus? status,
    List<Court>? courts,
    CourtFilter? filter,
    String? errorMessage,
    bool clearErrorMessage = false,
    GeoPointData? userLocation,
    bool? sortByDistance,
    bool? isLocating,
    LocationFailure? locationFailure,
    bool clearLocationFailure = false,
  }) {
    return CourtListState(
      status: status ?? this.status,
      courts: courts ?? this.courts,
      filter: filter ?? this.filter,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      userLocation: userLocation ?? this.userLocation,
      sortByDistance: sortByDistance ?? this.sortByDistance,
      isLocating: isLocating ?? this.isLocating,
      locationFailure: clearLocationFailure
          ? null
          : (locationFailure ?? this.locationFailure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    courts,
    filter,
    errorMessage,
    userLocation,
    sortByDistance,
    isLocating,
    locationFailure,
  ];
}
