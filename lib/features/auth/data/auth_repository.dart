import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/session_service.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const String passwordHelperText =
      'Use at least 8 characters with upper and lower case letters and a number.';
  static const String passwordErrorMessage =
      'Password must contain 8+ characters, upper/lower case letters, and a number.';

  static bool isValidPassword(String password) {
    if (password.length < 8) return false;
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    return true;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Login failed. Please check your internet connection.';
    }
  }

  Future<String?> uploadAvatar(String userId, String? localPhotoPath) async {
    if (localPhotoPath == null || localPhotoPath.isEmpty) return '';
    final file = File(localPhotoPath);
    if (!file.existsSync()) return '';
    final path = '$userId/avatar.jpg';
    await _supabase.storage
        .from('avatars')
        .upload(path, file, fileOptions: const FileOptions(upsert: true));
    return _supabase.storage.from('avatars').getPublicUrl(path);
  }

  Future<String?> signUp({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String address,
    required String role, // 'customer' or 'provider'
    String category = 'plumber',
    String? localPhotoPath,
  }) async {
    try {
      final res = await _supabase.auth.signUp(
        email: email.trim(),
        password: password.trim(),
      );
      final userId = res.user?.id;
      if (userId == null) return 'Could not create account.';
      final photoUrl = await uploadAvatar(userId, localPhotoPath);
      await _supabase.from('profiles').insert({
        'id': userId,
        'full_name': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'role': role,
        'category': category,
        'photo_url': photoUrl ?? '',
      });
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Registration failed. Please try again.';
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    await SessionService.clearSession();
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required String role,
    required String category,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    await _supabase
        .from('profiles')
        .update({
          'full_name': fullName.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
          'role': role,
          'category': category,
        })
        .eq('id', userId);
  }
}
