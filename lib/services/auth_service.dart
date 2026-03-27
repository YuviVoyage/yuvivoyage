// lib/services/auth_service.dar
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  String _hashPin(String pin) {
    final bytes = utf8.encode('${pin}yuvivoyage_salt_2024');
    return sha256.convert(bytes).toString();
  }

  Future<bool> hasPin() async {
    final stored = await _secure.read(key: AppConstants.pinKey);
    return stored != null;
  }

  Future<void> setPin(String pin) async {
    await _secure.write(key: AppConstants.pinKey, value: _hashPin(pin));
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _secure.read(key: AppConstants.pinKey);
    return stored == _hashPin(pin);
  }

  Future<void> clearPin() async {
    await _secure.delete(key: AppConstants.pinKey);
  }

  Future<String?> getPinHash() => _secure.read(key: AppConstants.pinKey);
}

// lib/services/local_storage_service.dart

class LocalStorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Theme
  String getTheme() => _prefs.getString(AppConstants.themeKey) ?? 'system';
  Future<void> setTheme(String theme) =>
      _prefs.setString(AppConstants.themeKey, theme);

  // Onboarding
  bool isOnboarded() => _prefs.getBool(AppConstants.onboardingKey) ?? false;
  Future<void> setOnboarded() =>
      _prefs.setBool(AppConstants.onboardingKey, true);

  // User UID cache
  String? getCachedUid() => _prefs.getString('cached_uid');
  Future<void> cacheUid(String uid) => _prefs.setString('cached_uid', uid);
  Future<void> clearCache() => _prefs.remove('cached_uid');

  // PIN verification status (for current session)
  bool isPinVerified() => _prefs.getBool('pin_verified') ?? false;
  Future<void> setPinVerified(bool verified) =>
      _prefs.setBool('pin_verified', verified);
}
