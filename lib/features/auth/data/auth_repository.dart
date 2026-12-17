import '../../../core/services/session_service.dart';

/// Temporary dummy authentication repository using `@gmail.com` validation.
/// Swap these simple async methods with Supabase Auth (`supabase_flutter`) later.
class AuthRepository {
  static const String passwordHelperText =
      'Minimum 8 characters with letters and numbers';
  static const String passwordErrorMessage =
      'Password must be at least 8 characters and include both letters and numbers.';

  static bool isValidPassword(String password) {
    if (password.length < 8) return false;
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    return hasLetter && hasNumber;
  }

  Future<String?> validateGmailCredentials({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final lowerEmail = trimmedEmail.toLowerCase();
    final atIndex = lowerEmail.indexOf('@');

    if (trimmedEmail.isEmpty ||
        !lowerEmail.endsWith('@gmail.com') ||
        atIndex <= 0) {
      return 'Please enter a valid @gmail.com email address.';
    }

    if (!isValidPassword(password.trim())) {
      return passwordErrorMessage;
    }

    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    return validateGmailCredentials(
      email: email,
      password: password,
    );
  }

  Future<String?> signUp({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String address,
  }) async {
    if (fullName.trim().isEmpty) return 'Please enter your full name.';
    final credError = await validateGmailCredentials(
      email: email,
      password: password,
    );
    if (credError != null) return credError;
    if (phone.trim().isEmpty) return 'Please enter your cell number.';
    if (address.trim().isEmpty) return 'Please enter your address.';

    return null;
  }

  Future<void> logout() async {
    await SessionService.clearSession();
  }
}
