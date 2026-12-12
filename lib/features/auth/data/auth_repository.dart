import '../../../core/services/session_service.dart';

/// Temporary dummy authentication repository using `@gmail.com` validation.
/// Swap these simple async methods with Supabase Auth (`supabase_flutter`) later.
class AuthRepository {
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

    if (password.trim().length < 4) {
      return 'Password must be at least 4 characters.';
    }

    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final error = await validateGmailCredentials(
      email: email,
      password: password,
    );
    if (error != null) return error;

    await SessionService.saveToken('dummy_token_${email.trim()}');
    return null;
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

    await SessionService.saveToken('dummy_token_${email.trim()}');
    return null;
  }

  Future<void> logout() async {
    await SessionService.clearToken();
  }
}
