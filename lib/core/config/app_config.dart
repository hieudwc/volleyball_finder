/// Cờ cấu hình truyền lúc chạy/build bằng `--dart-define`.
abstract final class AppConfig {
  /// Dùng dữ liệu giả (không cần Firebase, chạy offline):
  /// `flutter run --dart-define=USE_FAKE_DATA=true`
  static const bool useFakeData = bool.fromEnvironment('USE_FAKE_DATA');
}
