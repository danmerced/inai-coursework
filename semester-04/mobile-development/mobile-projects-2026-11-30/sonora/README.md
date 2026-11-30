# Sonora

## Запуск

Установите Flutter SDK (совместимый с Dart 3.14+) и Android Studio с Android SDK. Подключите Android-устройство или запустите эмулятор.

В корне этого проекта:

```bash
flutter create --platforms=android --project-name=sonora --org=com.example --no-pub .
flutter pub get
flutter run
```

Треки синтезируются локально; приложение демонстрирует работу музыкального плеера без потокового сервера.

## Происхождение

Собран из кода, полученного в [предоставленном диалоге Gemini](https://share.gemini.google/V7HKmI8EUzUe). Добавлена Android-конфигурация. Подготовлено 30.11.2026. Сборка и запуск на устройстве не проверены в текущем окружении.
