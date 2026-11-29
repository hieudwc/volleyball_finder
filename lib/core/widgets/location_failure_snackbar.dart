import 'package:flutter/material.dart';
import 'package:volleyball_finder/app/di.dart';
import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/core/services/location_service.dart';

extension LocationFailureMessage on LocationFailure {
  String get message => switch (this) {
    LocationFailure.serviceDisabled => AppStrings.locationServiceDisabled,
    LocationFailure.permissionDenied => AppStrings.locationPermissionDenied,
    LocationFailure.permissionDeniedForever =>
      AppStrings.locationPermissionDeniedForever,
    LocationFailure.unavailable => AppStrings.locationUnavailable,
  };
}

/// Hiện SnackBar giải thích vì sao không lấy được vị trí.
///
/// Với GPS tắt hoặc quyền bị từ chối vĩnh viễn, kèm nút mở Cài đặt.
void showLocationFailureSnackBar(
  BuildContext context,
  LocationFailure failure,
) {
  final locationService = getIt<LocationService>();
  final SnackBarAction? action = switch (failure) {
    LocationFailure.serviceDisabled => SnackBarAction(
      label: AppStrings.openSettings,
      onPressed: locationService.openLocationSettings,
    ),
    LocationFailure.permissionDeniedForever => SnackBarAction(
      label: AppStrings.openSettings,
      onPressed: locationService.openAppSettings,
    ),
    LocationFailure.permissionDenied || LocationFailure.unavailable => null,
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(failure.message), action: action));
}
