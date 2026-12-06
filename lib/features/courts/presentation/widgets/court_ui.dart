import 'package:flutter/widgets.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_icons.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

/// Icon và màu hiển thị cho từng loại sân / tiện ích.
extension CourtTypeUi on CourtType {
  IconData get icon => switch (this) {
    CourtType.indoor => AppIcons.indoor,
    CourtType.outdoor => AppIcons.outdoor,
    CourtType.beach => AppIcons.beach,
  };

  /// Màu nền ảnh tạm khi sân chưa có ảnh.
  Color get imageColor => switch (this) {
    CourtType.indoor => AppColors.imageIndoor,
    CourtType.outdoor => AppColors.imageOutdoor,
    CourtType.beach => AppColors.imageBeach,
  };
}

extension CourtAmenityUi on CourtAmenity {
  IconData get icon => switch (this) {
    CourtAmenity.lights => AppIcons.lights,
    CourtAmenity.parking => AppIcons.parking,
    CourtAmenity.wc => AppIcons.wc,
    CourtAmenity.locker => AppIcons.locker,
    CourtAmenity.shower => AppIcons.shower,
    CourtAmenity.drinks => AppIcons.drinks,
  };
}
