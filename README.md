# Шафка — Flutter (ЛР №3–4)

## Налаштування Firebase
1. Створіть проєкт у Firebase Console. Authentication → Sign-in method → увімкніть **Email/Password**.
   Analytics увімкнено за замовчуванням; Crashlytics → Enable.
2. `dart pub global activate flutterfire_cli`
3. У корені проєкту: `flutterfire configure` (згенерує `lib/firebase_options.dart` і `android/app/google-services.json`).
4. Android Gradle (новий формат Flutter):
   - `android/settings.gradle(.kts)` → блок `plugins`:
     `id("com.google.gms.google-services") version "4.4.2" apply false`
     `id("com.google.firebase.crashlytics") version "3.0.2" apply false`
   - `android/app/build.gradle(.kts)` → блок `plugins`:
     `id("com.google.gms.google-services")` та `id("com.google.firebase.crashlytics")`
   - `minSdk` = 23 (`minSdk = 23` у `defaultConfig`).
5. `flutter pub get && flutter run`

## Перевірка
- Analytics: DebugView (`adb shell setprop debug.firebase.analytics.app <applicationId>`), події: sign_up, login, logout, password_reset_requested, password_changed, profile_updated, screen_view.
- Crashlytics: Профіль → «Згенерувати тестову помилку», перезапустіть застосунок — звіт з'явиться в консолі за кілька хвилин (запускати без дебагера).

## ЛР №8 (flavors, CI/CD): див. LAB8_SETUP.md

```
flutter run --flavor dev  -t lib/main_dev.dart  --dart-define=FLAVOR=dev
flutter run --flavor prod -t lib/main_prod.dart --dart-define=FLAVOR=prod
```

## ЛР №7: Firestore, Supabase Storage, Open-Meteo

Налаштування перед запуском:
1. Firebase Console -> Firestore Database -> Create database; вкладка Rules -> вставити `firestore.rules` -> Publish.
2. Supabase -> новий проєкт -> SQL Editor -> виконати `supabase_storage_policies.sql`.
3. У `lib/core/config/supabase_config.dart` вписати Project URL та anon key (Project Settings -> API).
4. `flutter pub get`.
5. Android: у `android/app/src/main/AndroidManifest.xml` має бути
   `<uses-permission android:name="android.permission.INTERNET"/>`; якщо збірка скаржиться на minSdk,
   виставити `minSdk = 23` у `android/app/build.gradle`.
   iOS: у `ios/Runner/Info.plist` додати NSPhotoLibraryUsageDescription та NSCameraUsageDescription.

## Структура
lib/core        — config (Supabase), theme, widgets, utils (photo_picker), services
lib/data        — models (Firestore-мапінг), repositories (Firestore, Supabase Storage, Open-Meteo)
lib/domain      — outfit_suggester (правила ФВ-9)
lib/state       — Provider: Auth, Profile, Wardrobe, Outfits, Planner, Weather + ItemEditor, OutfitEditor
lib/features    — auth, profile, shell, wardrobe, outfits, calendar
