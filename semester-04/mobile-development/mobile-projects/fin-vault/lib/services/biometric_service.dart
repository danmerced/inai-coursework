import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricAuthResult {
  const BiometricAuthResult({
    required this.success,
    this.errorMessage,
  });

  final bool success;
  final String? errorMessage;
}

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!supported || !canCheck) return false;
      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<BiometricAuthResult> authenticate({
    required String reason,
  }) async {
    try {
      final available = await isAvailable();
      if (!available) {
        return const BiometricAuthResult(
          success: false,
          errorMessage:
              'Биометрия не настроена на устройстве. Используйте PIN-код.',
        );
      }

      final didAuth = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      return BiometricAuthResult(success: didAuth);
    } on PlatformException catch (e) {
      final msg = switch (e.code) {
        'NotAvailable' || 'NotEnrolled' =>
          'Отпечаток или Face ID не добавлены в настройках устройства.',
        'LockedOut' || 'PermanentlyLockedOut' =>
          'Биометрия временно заблокирована системой. Введите PIN-код.',
        _ => 'Не удалось выполнить биометрическую проверку.',
      };
      return BiometricAuthResult(success: false, errorMessage: msg);
    } catch (_) {
      return const BiometricAuthResult(
        success: false,
        errorMessage: 'Ошибка биометрии. Используйте PIN-код.',
      );
    }
  }
}
