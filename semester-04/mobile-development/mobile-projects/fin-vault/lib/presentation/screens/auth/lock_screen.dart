import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../state/app_scope.dart';
import '../../widgets/pin_pad_widget.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = '';
  String? _firstSetupPin;
  bool _isError = false;
  String? _statusMessage;
  bool _enableBioOnSetup = true;
  bool _autoPromptTriggered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sec = AppScope.of(context).security;
    if (!_autoPromptTriggered && sec.hasPin && sec.biometricEnabled) {
      _autoPromptTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tryBiometric();
      });
    }
  }

  Future<void> _tryBiometric() async {
    final sec = AppScope.of(context).security;
    final res = await sec.unlockWithBiometrics();
    if (!res.success && res.errorMessage != null && mounted) {
      setState(() => _statusMessage = res.errorMessage);
    }
  }

  Future<void> _onDigit(String digit) async {
    if (_pin.length >= 4) return;
    setState(() {
      _isError = false;
      _statusMessage = null;
      _pin += digit;
    });

    if (_pin.length == 4) {
      await Future.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;
      final sec = AppScope.of(context).security;

      if (!sec.hasPin) {
        // First-run PIN creation (2-step confirm)
        if (_firstSetupPin == null) {
          setState(() {
            _firstSetupPin = _pin;
            _pin = '';
          });
        } else if (_firstSetupPin == _pin) {
          await sec.setupPin(_pin, enableBiometrics: _enableBioOnSetup);
        } else {
          HapticFeedback.heavyImpact();
          setState(() {
            _isError = true;
            _statusMessage = 'PIN-коды не совпадают. Попробуйте снова.';
            _firstSetupPin = null;
            _pin = '';
          });
        }
      } else {
        final ok = await sec.verifyPin(_pin);
        if (!ok && mounted) {
          HapticFeedback.heavyImpact();
          setState(() {
            _isError = true;
            _statusMessage = sec.isLockedOut
                ? 'Слишком много попыток. Подождите ${sec.lockoutSecondsRemaining} сек.'
                : 'Неверный PIN-код';
            _pin = '';
          });
        }
      }
    }
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() {
      _isError = false;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sec = AppScope.of(context).security;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: sec,
      builder: (context, _) {
        final isSetup = !sec.hasPin;
        final title = isSetup
            ? (_firstSetupPin == null
                ? 'Создайте PIN-код'
                : 'Повторите PIN-код')
            : 'Вход в FinVault';

        final subtitle = sec.isLockedOut
            ? 'Повторите через ${sec.lockoutSecondsRemaining} сек.'
            : (_statusMessage ??
                (isSetup
                    ? 'PIN используется как запасной способ разблокировки'
                    : (sec.biometricEnabled
                        ? 'Введите PIN или используйте биометрию'
                        : 'Введите 4-значный PIN-код')));

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Icon(
                        isSetup
                            ? Icons.shield_outlined
                            : Icons.lock_outline_rounded,
                        size: 40,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: (_isError || sec.isLockedOut)
                            ? cs.error
                            : cs.onSurfaceVariant,
                        fontWeight: (_isError || sec.isLockedOut)
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    if (isSetup && sec.biometricAvailable) ...[
                      const SizedBox(height: 14),
                      FilterChip(
                        avatar: const Icon(Icons.fingerprint_rounded, size: 18),
                        label: const Text('Вход по отпечатку / Face ID'),
                        selected: _enableBioOnSetup,
                        onSelected: (v) =>
                            setState(() => _enableBioOnSetup = v),
                      ),
                    ],
                    const SizedBox(height: 28),
                    PinPadWidget(
                      pinLength: _pin.length,
                      onDigit: _onDigit,
                      onDelete: _onDelete,
                      isError: _isError,
                      disabled: sec.isLockedOut,
                      showBiometricButton: !isSetup && sec.biometricEnabled,
                      onBiometricTap: _tryBiometric,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
