import 'core/config/app_config.dart';
import 'main.dart';

/// Точка входу конфігурації prod:
///   flutter run --flavor prod -t lib/main_prod.dart --dart-define=FLAVOR=prod
Future<void> main() => runShafka(AppConfig.prod);
