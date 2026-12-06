import 'package:volleyball_finder/core/constants/app_strings.dart';
import 'package:volleyball_finder/features/auth/domain/auth_failure.dart';

extension AuthErrorMessage on AuthError {
  String get message => switch (this) {
    AuthError.cancelled => AppStrings.authCancelled,
    AuthError.invalidCredentials => AppStrings.authInvalidCredentials,
    AuthError.emailInUse => AppStrings.authEmailInUse,
    AuthError.weakPassword => AppStrings.authWeakPassword,
    AuthError.invalidEmail => AppStrings.authInvalidEmail,
    AuthError.userDisabled => AppStrings.authUserDisabled,
    AuthError.tooManyRequests => AppStrings.authTooManyRequests,
    AuthError.network => AppStrings.authNetwork,
    AuthError.providerDisabled => AppStrings.authProviderDisabled,
    AuthError.googleNotConfigured => AppStrings.authGoogleNotConfigured,
    AuthError.unknown => AppStrings.authUnknown,
  };
}

/// Kiểm tra định dạng email đơn giản ở phía app (Firebase kiểm tra lại).
bool isValidEmail(String value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
