import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../state/app_scope.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<bool> _guard(BuildContext context, String reason) async {
    final sec = AppScope.of(context).security;
    if (!sec.sensitiveBiometricEnabled) return true;
    if (sec.biometricAvailable) {
      return sec.confirmSensitiveAction(reason);
    }

    // PIN fallback dialog when biometrics aren't enrolled
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Подтвердите PIN-кодом'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Текущий PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              final valid = await sec.checkPinOnly(ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx, valid);
            },
            child: const Text('Подтвердить'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _changePin(BuildContext context) async {
    if (!await _guard(context, 'Подтвердите смену PIN-кода')) return;
    if (!context.mounted) return;
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Новый 4-значный PIN'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Новый PIN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              final pin = ctrl.text.trim();
              if (pin.length == 4) {
                await AppScope.of(context).security.changePin(pin);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN-код обновлён')),
                  );
                }
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Future<void> _editUsdRate(BuildContext context) async {
    final finance = AppScope.of(context).finance;
    final ctrl = TextEditingController(text: finance.usdRate.toStringAsFixed(2));
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Курс USD (KGS)'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: '1 USD в KGS'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              final rate =
                  double.tryParse(ctrl.text.trim().replaceAll(',', '.')) ?? 0;
              if (rate > 0) {
                await finance.updateUsdRate(rate);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyBackupJson(BuildContext context) async {
    if (!await _guard(context, 'Подтвердите экспорт резервной копии')) return;
    if (!context.mounted) return;
    final json = AppScope.of(context).finance.exportBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Резервная копия JSON скопирована в буфер обмена'),
        ),
      );
    }
  }

  Future<void> _importBackupJson(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Импорт резервной копии JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Вставьте скопированный JSON бэкап...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await AppScope.of(context)
                    .finance
                    .importBackupJson(ctrl.text.trim());
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Данные успешно восстановлены')),
                  );
                }
              } catch (_) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Некорректный формат JSON')),
                  );
                }
              }
            },
            child: const Text('Восстановить'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearAll(BuildContext context) async {
    if (!await _guard(context, 'Подтвердите удаление всех финансовых данных')) {
      return;
    }
    if (!context.mounted) return;
    await AppScope.of(context).finance.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Все данные очищены')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.security, app.theme, app.finance]),
      builder: (context, _) {
        final sec = app.security;

        return Scaffold(
          appBar: AppBar(title: const Text('Настройки')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Security Card
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.fingerprint_rounded),
                      title: const Text('Вход по биометрии'),
                      subtitle: Text(
                        sec.biometricAvailable
                            ? 'Отпечаток пальца или Face ID'
                            : 'Недоступно на устройстве',
                      ),
                      value: sec.biometricEnabled,
                      onChanged: sec.biometricAvailable
                          ? sec.setBiometricEnabled
                          : null,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.verified_user_outlined),
                      title: const Text('Защита важных действий'),
                      subtitle: const Text(
                        'Биометрия/PIN при экспорте, смене PIN и очистке',
                      ),
                      value: sec.sensitiveBiometricEnabled,
                      onChanged: sec.setSensitiveBiometric,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.screenshot_monitor_rounded),
                      title: const Text('Запрет скриншотов (Android)'),
                      subtitle: const Text('Скрывает экран в списке приложений'),
                      value: sec.screenshotProtection,
                      onChanged: sec.setScreenshotProtection,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.timer_outlined),
                      title: const Text('Автоблокировка'),
                      trailing: DropdownButton<int>(
                        value: sec.autoLockSeconds,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('Сразу')),
                          DropdownMenuItem(value: 30, child: Text('30 сек')),
                          DropdownMenuItem(value: 60, child: Text('1 мин')),
                          DropdownMenuItem(value: 300, child: Text('5 мин')),
                        ],
                        onChanged: (v) {
                          if (v != null) sec.setAutoLockSeconds(v);
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.pin_outlined),
                      title: const Text('Изменить PIN-код'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _changePin(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Data & Currency Card
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.currency_exchange_rounded),
                      title: const Text('Курс USD'),
                      subtitle: Text(
                        '1 USD = ${app.finance.usdRate.toStringAsFixed(2)} KGS',
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editUsdRate(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.copy_all_rounded),
                      title: const Text('Экспорт бэкапа (JSON)'),
                      subtitle: const Text('Скопировать все данные в буфер'),
                      onTap: () => _copyBackupJson(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.restore_rounded),
                      title: const Text('Импорт бэкапа (JSON)'),
                      subtitle: const Text('Восстановить из резервной копии'),
                      onTap: () => _importBackupJson(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.delete_forever_rounded, color: cs.error),
                      title: Text(
                        'Очистить все данные',
                        style: TextStyle(color: cs.error),
                      ),
                      onTap: () => _clearAll(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Theme Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Оформление Material You',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('Авто'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Светлая'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Тёмная'),
                          ),
                        ],
                        selected: {app.theme.themeMode},
                        onSelectionChanged: (v) =>
                            app.theme.setThemeMode(v.first),
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Динамическая тема (обои)'),
                        value: app.theme.useDynamicColor,
                        onChanged: app.theme.setUseDynamicColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
