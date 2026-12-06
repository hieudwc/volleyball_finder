import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/core/services/geolocator_location_service.dart';
import 'package:volleyball_finder/core/services/location_service.dart';
import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/courts/data/repositories/firestore_court_repository.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';

final GetIt getIt = GetIt.instance;

/// Đăng ký các dependency toàn ứng dụng bằng `get_it`.
///
/// [useFakeData]: dùng [FakeCourtRepository] thay cho Firestore (chạy offline,
/// widget test). Khi `false`, Firebase phải được khởi tạo trước.
void setupDependencies({bool useFakeData = false}) {
  if (!getIt.isRegistered<CourtRepository>()) {
    getIt.registerLazySingleton<CourtRepository>(
      () => useFakeData ? FakeCourtRepository() : FirestoreCourtRepository(),
    );
  }
  if (!getIt.isRegistered<LocationService>()) {
    getIt.registerLazySingleton<LocationService>(
      () => GeolocatorLocationService(),
    );
  }
}
