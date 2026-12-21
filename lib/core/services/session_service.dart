import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Simple data model for a persisted login session.
class SessionData {
  final String email;
  final String role; // 'customer' or 'provider'
  final String name;
  final String phone;
  final String address;
  final String? photoPath;
  final int expiryMs;

  const SessionData({
    required this.email,
    required this.role,
    required this.name,
    required this.phone,
    required this.address,
    this.photoPath,
    required this.expiryMs,
  });
}

/// Manages first-time onboarding status and timed login sessions via
/// SharedPreferences. Ready to sync with Supabase access tokens later.
class SessionService {
  /// Default session lifetime (easy to adjust for testing or production).
  static const Duration sessionDuration = Duration(hours: 24);

  // Onboarding key
  static const String _keyHasSeenOnboarding = 'has_seen_onboarding';

  // Session keys
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserRole = 'user_role';
  static const String _keyUserName = 'user_name';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserAddress = 'user_address';
  static const String _keyUserPhotoPath = 'user_photo_path';
  static const String _keySessionExpiry = 'session_expiry';

  // --- Onboarding Flag ---

  static Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasSeenOnboarding) ?? false;
  }

  static Future<void> markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasSeenOnboarding, true);
  }

  // --- Timed Login Session ---

  static Future<void> saveSession({
    required String email,
    required String role,
    required String name,
    required String phone,
    required String address,
    String? photoPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final expiry = DateTime.now().add(sessionDuration).millisecondsSinceEpoch;

    await prefs.setString(_keyUserEmail, email.trim());
    await prefs.setString(_keyUserRole, role);
    await prefs.setString(_keyUserName, name.trim());
    await prefs.setString(_keyUserPhone, phone.trim());
    await prefs.setString(_keyUserAddress, address.trim());
    await prefs.setInt(_keySessionExpiry, expiry);

    if (photoPath != null && photoPath.isNotEmpty) {
      await prefs.setString(_keyUserPhotoPath, photoPath);
    } else {
      await prefs.remove(_keyUserPhotoPath);
    }
  }

  static Future<bool> isSessionValid() async {
    final supabaseSession = Supabase.instance.client.auth.currentSession;
    if (supabaseSession == null || supabaseSession.isExpired) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    final expiry = prefs.getInt(_keySessionExpiry);
    if (expiry == null) return false;
    return DateTime.now().millisecondsSinceEpoch < expiry;
  }

  static Future<SessionData?> getSavedSession() async {
    final valid = await isSessionValid();
    if (!valid) {
      await clearSession();
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_keyUserEmail);
    final expiry = prefs.getInt(_keySessionExpiry);
    if (email == null || email.isEmpty || expiry == null) {
      await clearSession();
      return null;
    }

    return SessionData(
      email: email,
      role: prefs.getString(_keyUserRole) ?? 'customer',
      name: prefs.getString(_keyUserName) ?? '',
      phone: prefs.getString(_keyUserPhone) ?? '',
      address: prefs.getString(_keyUserAddress) ?? '',
      photoPath: prefs.getString(_keyUserPhotoPath),
      expiryMs: expiry,
    );
  }

  /// Clears only the login session keys, preserving `has_seen_onboarding`.
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserRole);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserPhone);
    await prefs.remove(_keyUserAddress);
    await prefs.remove(_keyUserPhotoPath);
    await prefs.remove(_keySessionExpiry);
  }
}
