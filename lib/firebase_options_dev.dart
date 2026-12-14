import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

import 'firebase_options.dart' as prod;

/// Параметри Firebase для конфігурації dev.
///
/// Поки dev використовує той самий Firebase-проєкт і ті самі параметри, що й prod
/// (це дозволено завданням). Якщо в Firebase Console додано окремий Android-додаток
/// для dev (applicationId із суфіксом .dev), перезапишіть цей файл командою:
///
///   flutterfire configure --project=<ID_ПРОЄКТУ> --platforms=android \
///     --android-app-id=<applicationId>.dev --out=lib/firebase_options_dev.dart
///
/// Згенерований файл містить той самий клас DefaultFirebaseOptions і замінить цю заглушку.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      prod.DefaultFirebaseOptions.currentPlatform;
}
