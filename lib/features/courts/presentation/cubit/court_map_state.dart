import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/core/utils/distance_utils.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

enum CourtMapStatus { initial, loading, success, failure }

class CourtMapState extends Equatable {
  const CourtMapState({
    this.status = CourtMapStatus.initial,
    this.courts = const [],
    this.errorMessage,
    this.userLocation,
    this.isLocating = false,
    this.locationFailure,
    this.filter = const CourtFilter(),
  });

  final CourtMapStatus status;
  final List<Court> courts;
  final String? errorMessage;

  /// Vị trí hiện tại của người dùng, `null` nếu chưa có hoặc không có quyền.
  final GeoPointData? userLocation;

  /// Đang lấy vị trí do người dùng bấm nút "Vị trí của tôi".
  final bool isLocating;

  /// Lỗi định vị gần nhất do người dùng yêu cầu (để UI hiện SnackBar).
  final LocationFailure? locationFailure;

  /// Từ khóa và loại sân đang lọc trên bản đồ (lọc ngay trên máy).
  final CourtFilter filter;

  /// Các sân hiển thị trên bản đồ sau khi áp [filter].
  List<Court> get visibleCourts =>
      filter.hasActiveFilter ? courts.where(filter.matches).toList() : courts;

  /// Khoảng cách (mét) từ người dùng tới [court], `null` nếu chưa có vị trí.
  double? distanceTo(Court court) {
    final location = userLocation;
    if (location == null) return null;
    return DistanceUtils.distanceInMeters(location, court.location);
  }

  CourtMapState copyWith({
    CourtMapStatus? status,
    List<Court>? courts,
    String? errorMessage,
    bool clearErrorMessage = false,
    GeoPointData? userLocation,
    bool? isLocating,
    LocationFailure? locationFailure,
    bool clearLocationFailure = false,
    CourtFilter? filter,
  }) {
    return CourtMapState(
      status: status ?? this.status,
      courts: courts ?? this.courts,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      userLocation: userLocation ?? this.userLocation,
      isLocating: isLocating ?? this.isLocating,
      locationFailure: clearLocationFailure
          ? null
          : (locationFailure ?? this.locationFailure),
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [
    status,
    courts,
    errorMessage,
    userLocation,
    isLocating,
    locationFailure,
    filter,
  ];
}
