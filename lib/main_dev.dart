import 'core/config/app_config.dart';
import 'main.dart';

/// Точка входу конфігурації dev:
///   flutter run --flavor dev -t lib/main_dev.dart --dart-define=FLAVOR=dev
Future<void> main() => runShafka(AppConfig.dev);
