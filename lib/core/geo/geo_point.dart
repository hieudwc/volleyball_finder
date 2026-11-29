import 'package:equatable/equatable.dart';

/// Tọa độ địa lý thuần Dart (không phụ thuộc Firebase hay plugin bản đồ).
class GeoPointData extends Equatable {
  const GeoPointData({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}
