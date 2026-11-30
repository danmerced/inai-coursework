import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/biometric_service.dart';
import '../services/privacy_service.dart';

class SecurityController extends ChangeNotifier {
  SecurityController(this._privacy, this._biometric);

  final PrivacyService _privacy;
  final BiometricService _biometric;

  bool _isInitialized = false;
  bool _hasPin = false;
  bool _isUnlocked = false;

  bool _biometricAvailable = false;
  bool _biometricEnabled = true;
  bool _sensitiveBiometricEnabled = true;
  bool _screenshotProtection = false;
  bool _stealthMode = false;
  int _autoLockSeconds = 30;

  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  DateTime? _pausedAt;
  Timer? _lockoutTimer;

  bool get isInitialized => _isInitialized;
  bool get hasPin => _hasPin;
  bool get isUnlocked => _isUnlocked;
  bool get biometricAvailable => _biometricAvailable;
  bool get biometricEnabled => _biometricEnabled && _biometricAvailable;
  bool get biometricPreference => _biometricEnabled;
  bool get sensitiveBiometricEnabled => _sensitiveBiometricEnabled;
  bool get screenshotProtection => _screenshotProtection;
  bool get stealthMode => _stealthMode;
  int get autoLockSeconds => _autoLockSeconds;

  bool get isLockedOut =>
      _lockoutUntil != null && DateTime.now().isBefore(_lockoutUntil!);

  int get lockoutSecondsRemaining {
    if (!isLockedOut) return 0;
    return _lockoutUntil!.difference(DateTime.now()).inSeconds + 1;
  }

  Future<void> init() async {
    final pin = await _privacy.readPin();
    _hasPin = pin != null && pin.length == 4;
    _biometricAvailable = await _biometric.isAvailable();
    _biometricEnabled = await _privacy.readBiometricEnabled();
    _sensitiveBiometricEnabled = await _privacy.readSensitiveBiometric();
    _screenshotProtection = await _privacy.readScreenshotProtection();
    _autoLockSeconds = await _privacy.readAutoLockSeconds();
    _stealthMode = await _privacy.readStealthMode();

    await _privacy.applyScreenshotProtection(_screenshotProtection);

    _isUnlocked = false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setupPin(String pin, {required bool enableBiometrics}) async {
    await _privacy.savePin(pin);
    await _privacy.saveBiometricEnabled(enableBiometrics);
    _hasPin = true;
    _biometricEnabled = enableBiometrics;
    _isUnlocked = true;
    _failedAttempts = 0;
    notifyListeners();
  }

  Future<bool> verifyPin(String inputPin) async {
    if (isLockedOut) return false;
    final saved = await _privacy.readPin();
    if (saved == inputPin) {
      _failedAttempts = 0;
      _lockoutUntil = null;
      _isUnlocked = true;
      notifyListeners();
      return true;
    }

    _failedAttempts++;
    if (_failedAttempts >= 5) {
      _lockoutUntil = DateTime.now().add(const Duration(seconds: 30));
      _failedAttempts = 0;
      _startLockoutTicker();
    }
    notifyListeners();
    return false;
  }

  void _startLockoutTicker() {
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!isLockedOut) {
        t.cancel();
      }
      notifyListeners();
    });
  }

  Future<BiometricAuthResult> unlockWithBiometrics() async {
    final res = await _biometric.authenticate(
      reason: 'Подтвердите личность для входа в FinVault',
    );
    if (res.success) {
      _failedAttempts = 0;
      _lockoutUntil = null;
      _isUnlocked = true;
      notifyListeners();
    }
    return res;
  }

  /// Guard for sensitive operations (delete all, export, change PIN, etc.).
  Future<bool> confirmSensitiveAction(String reason) async {
    if (!_sensitiveBiometricEnabled) return true;
    if (_biometricAvailable) {
      final res = await _biometric.authenticate(reason: reason);
      return res.success;
    }
    // Fallback handled by UI dialog if biometrics aren't available
    return false;
  }

  Future<bool> checkPinOnly(String inputPin) async {
    final saved = await _privacy.readPin();
    return saved == inputPin;
  }

  Future<void> changePin(String newPin) async {
    await _privacy.savePin(newPin);
    notifyListeners();
  }

  void lockNow() {
    if (!_hasPin) return;
    _isUnlocked = false;
    notifyListeners();
  }

  void onAppPaused() {
    if (!_hasPin || !_isUnlocked) return;
    _pausedAt = DateTime.now();
    if (_autoLockSeconds == 0) {
      _isUnlocked = false;
      notifyListeners();
    }
  }

  void onAppResumed() {
    if (!_hasPin || !_isUnlocked || _pausedAt == null) return;
    final elapsed = DateTime.now().difference(_pausedAt!).inSeconds;
    _pausedAt = null;
    if (elapsed >= _autoLockSeconds) {
      _isUnlocked = false;
      notifyListeners();
    }
  }

  Future<void> setBiometricEnabled(bool value) async {
    _biometricEnabled = value;
    await _privacy.saveBiometricEnabled(value);
    notifyListeners();
  }

  Future<void> setSensitiveBiometric(bool value) async {
    _sensitiveBiometricEnabled = value;
    await _privacy.saveSensitiveBiometric(value);
    notifyListeners();
  }

  Future<void> setScreenshotProtection(bool value) async {
    _screenshotProtection = value;
    await _privacy.saveScreenshotProtection(value);
    notifyListeners();
  }

  Future<void> setAutoLockSeconds(int seconds) async {
    _autoLockSeconds = seconds;
    await _privacy.saveAutoLockSeconds(seconds);
    notifyListeners();
  }

  Future<void> toggleStealthMode() async {
    _stealthMode = !_stealthMode;
    await _privacy.saveStealthMode(_stealthMode);
    notifyListeners();
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }
}
