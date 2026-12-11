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

## Структура (ЛР №5)
lib/core        — theme, спільні віджети (widgets/), utils (validators, formatters), services
lib/data        — models (Item, Outfit, PlannedOutfit, Weather, Category, UserProfile),
                  local (LocalStorage на shared_preferences, LocalCollection), repositories, seed_data
lib/domain      — outfit_suggester (підбір образу за погодою / випадково)
lib/state       — Provider: AuthProvider, ProfileProvider, WardrobeProvider,
                  OutfitsProvider, PlannerProvider, WeatherProvider
lib/features    — auth, profile, shell, wardrobe, outfits, calendar

## Керування станом
MultiProvider у main.dart. Дані (речі, комплекти, календар) завантажуються через
ChangeNotifierProxyProvider<AuthProvider, …> окремо для кожного uid. Перший запуск —
hardcoded seed, далі — локальний кеш (SharedPreferences). Налаштування (фільтр категорії,
місто погоди) зберігаються в LocalStorage.

Після `flutter pub get` запустіть `flutter analyze` — код писався без доступу до SDK.
