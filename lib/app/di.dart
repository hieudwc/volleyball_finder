import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/features/courts/data/repositories/fake_court_repository.dart';
import 'package:volleyball_finder/features/courts/domain/repositories/court_repository.dart';

final GetIt getIt = GetIt.instance;

/// Đăng ký các dependency toàn ứng dụng bằng `get_it`.
void setupDependencies() {
  if (!getIt.isRegistered<CourtRepository>()) {
    getIt.registerLazySingleton<CourtRepository>(
      () => FakeCourtRepository(),
    );
  }
}
