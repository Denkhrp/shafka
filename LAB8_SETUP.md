# Лабораторна робота: flavors (dev / prod) та CI/CD — що зробити вручну

Код Flutter уже підготовлено (`lib/main_dev.dart`, `lib/main_prod.dart`, `AppConfig`, тести,
workflow). Нижче — кроки, які потребують ваших налаштувань Android, Firebase і GitHub.
Платформа: **Android**. CI/CD: **GitHub Actions + Firebase App Distribution**.

---------------------------------------------------------------------------------------------

## ЧАСТИНА 1. Flavors dev / prod (Android Product Flavors)

### 1.1. Визначте тип Gradle-файлу
Відкрийте `android/app/` і подивіться, який файл є:
* `build.gradle.kts` — Kotlin DSL (новіші проєкти Flutter);
* `build.gradle` — Groovy.

Запишіть ваш `applicationId` (рядок `applicationId = "..."` у блоці `defaultConfig`), наприклад
`com.example.shafka`. Нижче він позначений як `<applicationId>`.

### 1.2. Додайте flavors у `android/app/build.gradle(.kts)`
Усередині блоку `android { ... }` (після `defaultConfig { ... }`) додайте.

**Kotlin DSL (`build.gradle.kts`):**
```kotlin
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Шафка Dev")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "Шафка")
        }
    }
```

**Groovy (`build.gradle`):**
```groovy
    flavorDimensions "env"
    productFlavors {
        dev {
            dimension "env"
            applicationIdSuffix ".dev"
            versionNameSuffix "-dev"
            resValue "string", "app_name", "Шафка Dev"
        }
        prod {
            dimension "env"
            resValue "string", "app_name", "Шафка"
        }
    }
```

### 1.3. Назва застосунку з ресурсів
У `android/app/src/main/AndroidManifest.xml` у тезі `<application ...>` замініть
`android:label="shafka"` (або як у вас) на:
```xml
android:label="@string/app_name"
```
Якщо в `android/app/src/main/res/values/strings.xml` уже є рядок `app_name`, видаліть його
(інакше буде помилка дубльованого ресурсу).

### 1.4. Firebase для dev-пакета (`<applicationId>.dev`)
Через суфікс `.dev` у dev-збірки інший ідентифікатор пакета, тому Firebase має знати про нього.

Варіант А (рекомендовано, обидві збірки можна встановити одночасно):
1. Firebase Console → Project settings → Your apps → **Add app → Android**.
2. Package name: `<applicationId>.dev` (наприклад `com.example.shafka.dev`) → Register.
3. Завантажте новий `google-services.json` (він міститиме **обидва** додатки) і замініть
   `android/app/google-services.json`.
4. Запишіть **App ID** обох додатків (`1:…:android:…`) — знадобляться для CI.
5. (За бажанням, окремі параметри для dev) виконайте з кореня проєкту:
   ```
   flutterfire configure --project=<ID_ПРОЄКТУ> --platforms=android \
     --android-app-id=<applicationId>.dev --out=lib/firebase_options_dev.dart
   ```
   Файл замінить заглушку `lib/firebase_options_dev.dart`. Якщо пропустити — dev використовує
   параметри prod (це дозволено завданням).
6. Аутентифікація «пошта + пароль» працює без SHA-ключів.

Варіант Б (без змін у Firebase): у `build.gradle` **приберіть** рядок `applicationIdSuffix ".dev"`.
Тоді flavors відрізняються назвою застосунку та суфіксом версії, а пакет один і той самий.
У цьому разі `FIREBASE_APP_ID_DEV` та `FIREBASE_APP_ID_PROD` у CI будуть однаковими.

### 1.5. Команди запуску
```
flutter pub get

# dev: назва «Шафка Dev», стрічка DEV, Crashlytics вимкнено
flutter run --flavor dev -t lib/main_dev.dart --dart-define=FLAVOR=dev

# prod: назва «Шафка», Crashlytics увімкнено
flutter run --flavor prod -t lib/main_prod.dart --dart-define=FLAVOR=prod

# збірка APK
flutter build apk --release --flavor dev  -t lib/main_dev.dart  --dart-define=FLAVOR=dev
flutter build apk --release --flavor prod -t lib/main_prod.dart --dart-define=FLAVOR=prod
```
У VS Code є готові конфігурації запуску «Шафка (dev)» та «Шафка (prod)» (`.vscode/launch.json`).

Ключі Supabase: або впишіть їх у `defaultValue` в `lib/core/config/supabase_config.dart`
(`_defaultUrl`, `_defaultAnonKey`), або додайте до команд
`--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.

### 1.6. Що показати у звіті (перевірка роботи)
1. Фрагмент `build.gradle(.kts)` з `productFlavors` та `AndroidManifest.xml` (label).
2. Скриншот терміналу з двома командами запуску.
3. Скриншот меню застосунків пристрою: обидві іконки з різними назвами «Шафка Dev» і «Шафка»
   (за варіанту А обидві встановлені одночасно).
4. Скриншоти застосунку: dev — стрічка **DEV** у куті та рядок «Шафка Dev · середовище: dev»
   на вкладці «Профіль»; prod — без стрічки й з рядком «Шафка · середовище: prod».
5. Таблиця відмінностей: applicationId, назва, стрічка DEV, Crashlytics (dev вимкнено), `AppConfig`.

---------------------------------------------------------------------------------------------

## ЧАСТИНА 2. CI/CD (GitHub Actions → Firebase App Distribution)

Workflow уже лежить у `.github/workflows/android.yml`. Етапи: checkout → Java 17 → Flutter →
`flutter pub get` → `flutter analyze --no-fatal-infos` → `flutter test` → `flutter build apk`
(flavor за гілкою: `develop` → dev, `main` → prod; вручну — на вибір) → артефакт APK →
Firebase App Distribution (не для pull request).

### 2.1. Репозиторій
1. Репозиторій з лаби 3 має бути на GitHub; скопіюйте до нього проєкт (разом із папкою `.github`).
2. Переконайтеся, що в репозиторії закомічені `lib/firebase_options.dart` та
   `android/app/google-services.json`. Якщо `google-services.json` у `.gitignore`, не комітьте його,
   а додайте секрет `GOOGLE_SERVICES_JSON` (п. 2.4).
3. Створіть гілки `develop` і `main`, зробіть push.

### 2.2. Firebase App Distribution
1. Firebase Console → **Release & Monitor → App Distribution** → Get started.
2. Вкладка **Testers & Groups** → створіть групу з назвою **testers** (саме так, як у workflow)
   і додайте свою пошту.
3. Завантажте на телефон застосунок «App Tester» або відкривайте лист-запрошення.

### 2.3. Сервісний акаунт для CI
1. Google Cloud Console (той самий проєкт) → **IAM & Admin → Service Accounts → Create**.
2. Роль: **Firebase App Distribution Admin**.
3. Відкрийте створений акаунт → **Keys → Add key → JSON** — завантажиться файл.
4. APIs & Services → Library → увімкніть **Firebase App Distribution API**.

### 2.4. Секрети GitHub
Репозиторій → Settings → Secrets and variables → Actions → New repository secret:

| Секрет | Значення |
|---|---|
| `FIREBASE_SERVICE_ACCOUNT` | увесь вміст JSON-файлу з п. 2.3 |
| `FIREBASE_APP_ID_DEV` | App ID dev-додатка (`1:…:android:…`) |
| `FIREBASE_APP_ID_PROD` | App ID prod-додатка |
| `SUPABASE_URL` | Project URL Supabase |
| `SUPABASE_ANON_KEY` | anon key Supabase |
| `GOOGLE_SERVICES_JSON` | (лише якщо файл не в репозиторії) вміст `google-services.json` |

App ID: Firebase Console → Project settings → Your apps → «App ID».

### 2.5. Запуск і перевірка
1. Push у `develop` → збирається **dev**; push у `main` → **prod**. Або: Actions →
   *Android CI/CD* → **Run workflow** → оберіть flavor.
2. У вкладці Actions відкрийте запуск: усі кроки мають бути зеленими.
3. У «Artifacts» внизу сторінки запуску лежить APK (`shafka-dev-apk` / `shafka-prod-apk`).
4. У Firebase App Distribution з'явиться новий реліз; встановіть його з телефона.

### 2.6. Що показати у звіті
1. Вміст `android.yml` (код або скриншот).
2. Скриншот сторінки запуску Actions з усіма етапами та конфігурацією (flavor у назві кроку).
3. Лог кроків `flutter analyze`, `flutter test`, `flutter build apk` (фрагмент).
4. Скриншот артефакту (Artifacts) та релізу у Firebase App Distribution.
5. Скриншот застосунку, встановленого з App Distribution (назва «Шафка Dev», стрічка DEV).

### 2.7. Типові проблеми
* `No matching client found for package name` — у `google-services.json` немає dev-пакета
  (див. п. 1.4) або використовується Варіант Б із суфіксом.
* `flutter analyze` падає — виправте попередження/помилки (інформаційні повідомлення не блокують).
* `Flutter SDK version` — якщо локально старіша версія, закріпіть її в workflow:
  `flutter-version: '3.x.y'` (дізнатися: `flutter --version`) замість `channel: stable`.
* 403 / PERMISSION_DENIED від App Distribution — не вистачає ролі сервісного акаунта або
  не ввімкнено API (п. 2.3).
* `Task assembleDevRelease not found` — flavors додано не в той файл Gradle або не збережено.
