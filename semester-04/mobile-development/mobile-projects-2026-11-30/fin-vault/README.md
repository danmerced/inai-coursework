# FinVault

## Запуск

Установите Flutter SDK (совместимый с Dart 3.14+) и Android Studio с Android SDK. Подключите Android-устройство или запустите эмулятор.

В корне этого проекта:

```bash
flutter create --platforms=android --project-name=fin_vault --org=com.example --no-pub .
flutter pub get
flutter run
```

Для проверки биометрии используйте Android-устройство или эмулятор с настроенным отпечатком.

## Происхождение

Собран из кода, полученного в [предоставленном диалоге Gemini](https://share.gemini.google/tG3C2l3ipvMK). Использована последняя версия файлов, включая Kotlin-компонент и разрешение биометрии. Добавлена Android-конфигурация. Подготовлено 30.11.2026. Сборка и запуск на устройстве не проверены в текущем окружении.
