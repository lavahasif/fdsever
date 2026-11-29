import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages SiteGuard's optional 4-6 digit PIN protection (salted SHA-256),
/// optional 50-Dhikr unblock friction toggle, and onboarding completion flag.
class SiteGuardPinService {
  static const String _keyPinHash = 'siteguard_pin_hash';
  static const String _keyPinSalt = 'siteguard_pin_salt';
  static const String _keyRequireDhikr = 'siteguard_require_dhikr_unblock';
  static const String _keyOnboardingDone = 'siteguard_onboarding_done';

  Future<bool> isPinEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    final hash = prefs.getString(_keyPinHash);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = _generateSalt();
    final hash = _hashPin(pin, salt);
    await prefs.setString(_keyPinSalt, salt);
    await prefs.setString(_keyPinHash, hash);
  }

  Future<bool> verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = prefs.getString(_keyPinSalt);
    final storedHash = prefs.getString(_keyPinHash);
    if (salt == null || storedHash == null) return true;
    return _hashPin(pin, salt) == storedHash;
  }

  Future<void> clearPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPinHash);
    await prefs.remove(_keyPinSalt);
  }

  Future<bool> isRequireDhikrEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRequireDhikr) ?? true;
  }

  Future<void> setRequireDhikrEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRequireDhikr, enabled);
  }

  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingDone) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingDone, completed);
  }

  String _generateSalt() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt::$pin');
    return sha256.convert(bytes).toString();
  }
}
