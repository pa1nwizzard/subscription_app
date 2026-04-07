# Subscription App - Flutter

## Архитектура: MVVM + Provider

**Model** (`SubscriptionModel`) ← **ViewModel** (`SubscriptionProvider`) ← **View** (Screens) ← **Storage** (SharedPreferences)

## Структура

```
lib/
├── main.dart
├── models/subscription_model.dart # Типы подписки, проверка срока
├── providers/subscription_provider.dart # Покупка, загрузка, сброс
├── screens/
│ ├── onboarding_screen.dart # 2 экрана, кнопка "Продолжить"
│ ├── paywall_screen.dart # Месяц (499) / Год (3990, -33%)
│ └── home_screen.dart # Контент, инфо, сброс (🔄)
└── widgets/subscription_card.dart
```

## Функционал
- Онбординг → Paywall → Главный экран
- Подписка сохраняется в SharedPreferences (JSON)
- При повторном запуске → сразу главный экран (если активна)
- Кнопки: ℹ️ (инфо), 🛒 (paywall), 🔄 (сброс для теста)

## Что улучшить
- Реальный биллинг (RevenueCat)
- Clean Architecture + get_it
- Push-уведомления об окончании
- Темная тема, анимации
- Unit/Widget тесты
- Локализация (ru/en)

## Запуск
```bash
flutter pub get
flutter run
```
