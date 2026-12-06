import 'package:get_it/get_it.dart';
import 'package:volleyball_finder/features/auth/data/fake_auth_repository.dart';
import 'package:volleyball_finder/features/auth/data/firebase_auth_repository.dart';
import 'package:volleyball_finder/features/auth/domain/auth_repository.dart';
import 'package:volleyball_finder/features/favorites/data/fake_favorites_repository.dart';
import 'package:volleyball_finder/features/favorites/data/firestore_favorites_repository.dart';
import 'package:volleyball_finder/features/favorites/domain/favorites_repository.dart';
import 'package:volleyball_finder/features/matches/data/fake_match_repository.dart';
import 'package:volleyball_finder/features/matches/data/firestore_match_repository.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';
import 'package:volleyball_finder/features/profile/data/fake_profile_repository.dart';
import 'package:volleyball_finder/features/reviews/data/fake_review_repository.dart';
import 'package:volleyball_finder/features/reviews/data/firestore_review_repository.dart';
import 'package:volleyball_finder/features/reviews/domain/review_repository.dart';
import 'package:volleyball_finder/features/profile/data/firestore_profile_repository.dart';
import 'package:volleyball_finder/features/profile/domain/profile_repository.dart';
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
  if (!getIt.isRegistered<AuthRepository>()) {
    getIt.registerLazySingleton<AuthRepository>(
      () => useFakeData ? FakeAuthRepository() : FirebaseAuthRepository(),
    );
  }
  if (!getIt.isRegistered<ProfileRepository>()) {
    getIt.registerLazySingleton<ProfileRepository>(
      () =>
          useFakeData ? FakeProfileRepository() : FirestoreProfileRepository(),
    );
  }
  if (!getIt.isRegistered<FavoritesRepository>()) {
    getIt.registerLazySingleton<FavoritesRepository>(
      () => useFakeData
          ? FakeFavoritesRepository()
          : FirestoreFavoritesRepository(),
    );
  }
  if (!getIt.isRegistered<ReviewRepository>()) {
    getIt.registerLazySingleton<ReviewRepository>(
      () => useFakeData
          // Bản giả cập nhật luôn điểm của sân mẫu, như transaction thật.
          ? FakeReviewRepository(
              courts: getIt<CourtRepository>() as FakeCourtRepository,
            )
          : FirestoreReviewRepository(),
    );
  }
  if (!getIt.isRegistered<MatchRepository>()) {
    getIt.registerLazySingleton<MatchRepository>(
      () => useFakeData ? FakeMatchRepository() : FirestoreMatchRepository(),
    );
  }
  if (!getIt.isRegistered<LocationService>()) {
    getIt.registerLazySingleton<LocationService>(
      () => GeolocatorLocationService(),
    );
  }
}
