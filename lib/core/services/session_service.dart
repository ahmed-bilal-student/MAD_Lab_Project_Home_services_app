/// Session and access-token service placeholder.
/// Returns `false` right now since there is no backend yet.
/// Later, replace the body of `hasValidToken()` with Supabase Auth's
/// `Supabase.instance.client.auth.currentSession?.accessToken != null`.
class SessionService {
  static String? _accessToken;

  static Future<bool> hasValidToken() async {
    // No persistent backend token yet; always start at LoginScreen on fresh launch.
    return _accessToken != null && _accessToken!.isNotEmpty;
  }

  static Future<void> saveToken(String token) async {
    _accessToken = token;
  }

  static Future<void> clearToken() async {
    _accessToken = null;
  }
}
