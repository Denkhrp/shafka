import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide LocalStorage;

import 'core/config/app_config.dart';
import 'core/config/supabase_config.dart';
import 'core/services/analytics_service.dart';
import 'core/theme/app_theme.dart';
import 'data/local/local_storage.dart';
import 'data/repositories/items_repository.dart';
import 'data/repositories/outfits_repository.dart';
import 'data/repositories/photo_storage_repository.dart';
import 'data/repositories/planned_outfits_repository.dart';
import 'data/repositories/users_repository.dart';
import 'data/repositories/weather_repository.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/data/auth_repository.dart';
import 'firebase_options.dart' as prod_options;
import 'firebase_options_dev.dart' as dev_options;
import 'state/auth_provider.dart';
import 'state/outfits_provider.dart';
import 'state/planner_provider.dart';
import 'state/profile_provider.dart';
import 'state/wardrobe_provider.dart';
import 'state/weather_provider.dart';

/// Запуск за `--dart-define=FLAVOR=dev|prod` (за замовчуванням dev).
/// Для flavor-збірок Android використовуються lib/main_dev.dart та lib/main_prod.dart.
Future<void> main() => runShafka(AppConfig.fromEnvironment());

Future<void> runShafka(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: config.isDev
        ? dev_options.DefaultFirebaseOptions.currentPlatform
        : prod_options.DefaultFirebaseOptions.currentPlatform,
  );

  // Crashlytics (на вебі не підтримується): у dev звіти про збої не надсилаються.
  if (!kIsWeb) {
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(config.crashlyticsEnabled);
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // Хмарне файлове сховище (Supabase Storage); авторизація лишається у Firebase.
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  final storage = await LocalStorage.create(); // SharedPreferences (налаштування)
  runApp(ShafkaApp(
    config: config,
    authRepository: AuthRepository(),
    storage: storage,
  ));
}

class ShafkaApp extends StatelessWidget {
  const ShafkaApp({
    super.key,
    required this.config,
    required this.authRepository,
    required this.storage,
  });

  final AppConfig config;
  final AuthRepository authRepository;
  final LocalStorage storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppConfig>.value(value: config),

        // Репозиторії: Firestore, Supabase Storage, Open-Meteo (REST).
        Provider<UsersRepository>(create: (_) => FirestoreUsersRepository()),
        Provider<ItemsRepository>(create: (_) => FirestoreItemsRepository()),
        Provider<OutfitsRepository>(create: (_) => FirestoreOutfitsRepository()),
        Provider<PlannedOutfitsRepository>(
            create: (_) => FirestorePlannedOutfitsRepository()),
        Provider<PhotoStorageRepository>(
            create: (_) => SupabasePhotoStorageRepository()),
        Provider<WeatherRepository>(create: (_) => OpenMeteoWeatherRepository()),

        // Авторизація та профіль.
        ChangeNotifierProvider(
          lazy: false,
          create: (ctx) => AuthProvider(authRepository, ctx.read<UsersRepository>()),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (ctx) => ProfileProvider(
            authRepository,
            ctx.read<UsersRepository>(),
            ctx.read<PhotoStorageRepository>(),
          ),
        ),
        // Дані застосунку: окремі для кожного користувача (uid із AuthProvider).
        ChangeNotifierProxyProvider<AuthProvider, WardrobeProvider>(
          lazy: false,
          create: (ctx) => WardrobeProvider(ctx.read<ItemsRepository>(),
              ctx.read<PhotoStorageRepository>(), storage),
          update: (_, auth, wardrobe) => wardrobe!..attachOwner(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, OutfitsProvider>(
          lazy: false,
          create: (ctx) => OutfitsProvider(ctx.read<OutfitsRepository>()),
          update: (_, auth, outfits) => outfits!..attachOwner(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, PlannerProvider>(
          lazy: false,
          create: (ctx) => PlannerProvider(ctx.read<PlannedOutfitsRepository>()),
          update: (_, auth, planner) => planner!..attachOwner(auth.uid),
        ),
        ChangeNotifierProvider(
          create: (ctx) => WeatherProvider(ctx.read<WeatherRepository>(), storage),
        ),
      ],
      child: MaterialApp(
        title: config.appName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        // У dev-збірці в куті екрана відображається стрічка DEV.
        builder: (context, child) => (config.isDev && child != null)
            ? Banner(
                message: 'DEV',
                location: BannerLocation.topEnd,
                child: child,
              )
            : (child ?? const SizedBox.shrink()),
        locale: const Locale('uk'),
        supportedLocales: const [Locale('uk'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        navigatorObservers: [AnalyticsService.observer], // автоматичні screen_view
        home: const AuthGate(), // відновлення сеансу + вибір екрана входу / головного
      ),
    );
  }
}
