/// Конфігурація (flavor) застосунку: dev — розробка, prod — випуск.
enum AppFlavor { dev, prod }

/// Параметри середовища. Обирається точкою входу (`lib/main_dev.dart`,
/// `lib/main_prod.dart`) або параметром `--dart-define=FLAVOR=dev|prod`.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.crashlyticsEnabled,
  });

  final AppFlavor flavor;

  /// Назва застосунку (заголовок, екран профілю).
  final String appName;

  /// Чи надсилати звіти про збої в Crashlytics (у dev — вимкнено).
  final bool crashlyticsEnabled;

  static const dev = AppConfig(
    flavor: AppFlavor.dev,
    appName: 'Шафка Dev',
    crashlyticsEnabled: false,
  );

  static const prod = AppConfig(
    flavor: AppFlavor.prod,
    appName: 'Шафка',
    crashlyticsEnabled: true,
  );

  static const _flavorName = String.fromEnvironment('FLAVOR', defaultValue: 'dev');

  /// Конфігурація за `--dart-define=FLAVOR=...` (за замовчуванням dev).
  factory AppConfig.fromEnvironment() =>
      _flavorName == 'prod' ? AppConfig.prod : AppConfig.dev;

  bool get isDev => flavor == AppFlavor.dev;

  /// «dev» або «prod» — для відображення в інтерфейсі та логах.
  String get label => flavor.name;
}
