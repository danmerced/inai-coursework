import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrivacyService {
  static const MethodChannel _channel = MethodChannel('fin_vault/privacy');
  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  static const _kPin = 'fv_user_pin';
  static const _kBiometricEnabled = 'fv_biometric_enabled';
  static const _kSensitiveBiometric = 'fv_sensitive_biometric';
  static const _kScreenshotProtection = 'fv_screenshot_protection';
  static const _kAutoLockSeconds = 'fv_auto_lock_seconds';
  static const _kStealthMode = 'fv_stealth_mode';

  Future<String?> readPin() => _secure.read(key: _kPin);

  Future<void> savePin(String pin) => _secure.write(key: _kPin, value: pin);

  Future<bool> readBiometricEnabled() async {
    final val = await _secure.read(key: _kBiometricEnabled);
    return val == null ? true : val == 'true';
  }

  Future<void> saveBiometricEnabled(bool value) =>
      _secure.write(key: _kBiometricEnabled, value: value.toString());

  Future<bool> readSensitiveBiometric() async {
    final val = await _secure.read(key: _kSensitiveBiometric);
    return val == null ? true : val == 'true';
  }

  Future<void> saveSensitiveBiometric(bool value) =>
      _secure.write(key: _kSensitiveBiometric, value: value.toString());

  Future<bool> readScreenshotProtection() async {
    final val = await _secure.read(key: _kScreenshotProtection);
    return val == 'true';
  }

  Future<void> saveScreenshotProtection(bool value) async {
    await _secure.write(key: _kScreenshotProtection, value: value.toString());
    await applyScreenshotProtection(value);
  }

  Future<int> readAutoLockSeconds() async {
    final raw = await _secure.read(key: _kAutoLockSeconds);
    return int.tryParse(raw ?? '') ?? 30;
  }

  Future<void> saveAutoLockSeconds(int seconds) =>
      _secure.write(key: _kAutoLockSeconds, value: seconds.toString());

  Future<bool> readStealthMode() async {
    final val = await _secure.read(key: _kStealthMode);
    return val == 'true';
  }

  Future<void> saveStealthMode(bool value) =>
      _secure.write(key: _kStealthMode, value: value.toString());

  Future<void> applyScreenshotProtection(bool enabled) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('setScreenshotProtection', {
        'enabled': enabled,
      });
    } catch (_) {
      // Ignore on unsupported platforms or tests
    }
  }
}
