import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PinPadWidget extends StatelessWidget {
  const PinPadWidget({
    super.key,
    required this.pinLength,
    required this.onDigit,
    required this.onDelete,
    this.isError = false,
    this.disabled = false,
    this.showBiometricButton = false,
    this.onBiometricTap,
  });

  final int pinLength;
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final bool isError;
  final bool disabled;
  final bool showBiometricButton;
  final VoidCallback? onBiometricTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Animated PIN indicator dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final filled = index < pinLength;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: filled ? 18 : 15,
              height: filled ? 18 : 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isError
                    ? cs.error
                    : filled
                        ? cs.primary
                        : Colors.transparent,
                border: Border.all(
                  color: isError
                      ? cs.error
                      : filled
                          ? cs.primary
                          : cs.outline,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 36),

        // Numeric grid
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            children: [
              _buildRow(context, ['1', '2', '3']),
              const SizedBox(height: 14),
              _buildRow(context, ['4', '5', '6']),
              const SizedBox(height: 14),
              _buildRow(context, ['7', '8', '9']),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: showBiometricButton
                        ? IconButton.filledTonal(
                            onPressed: disabled ? null : onBiometricTap,
                            icon: const Icon(
                              Icons.fingerprint_rounded,
                              size: 32,
                            ),
                            tooltip: 'Войти по биометрии',
                          )
                        : const SizedBox.shrink(),
                  ),
                  _digitButton(context, '0'),
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: IconButton(
                      onPressed: disabled || pinLength == 0
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              onDelete();
                            },
                      icon: const Icon(
                        Icons.backspace_outlined,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: digits.map((d) => _digitButton(context, d)).toList(),
    );
  }

  Widget _digitButton(BuildContext context, String digit) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 76,
      height: 76,
      child: Material(
        color: cs.surfaceContainerHigh,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  onDigit(digit);
                },
          child: Center(
            child: Text(
              digit,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
