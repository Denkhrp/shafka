import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/services/analytics_service.dart';
import 'core/theme/app_theme.dart';
import 'data/local/local_storage.dart';
import 'data/repositories/item_repository.dart';
import 'data/repositories/outfit_repository.dart';
import 'data/repositories/planned_outfit_repository.dart';
import 'data/repositories/weather_repository.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/data/auth_repository.dart';
import 'firebase_options.dart';
import 'state/auth_provider.dart';
import 'state/outfits_provider.dart';
import 'state/planner_provider.dart';
import 'state/profile_provider.dart';
import 'state/wardrobe_provider.dart';
import 'state/weather_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Crashlytics (на вебі не підтримується): усі помилки Flutter та асинхронні помилки.
  if (!kIsWeb) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  final storage = await LocalStorage.create(); // SharedPreferences
  runApp(ShafkaApp(authRepository: AuthRepository(), storage: storage));
}

class ShafkaApp extends StatelessWidget {
  const ShafkaApp({
    super.key,
    required this.authRepository,
    required this.storage,
  });

  final AuthRepository authRepository;
  final LocalStorage storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Авторизація та профіль (Firebase Auth).
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => ProfileProvider(authRepository),
        ),
        // Дані застосунку: окремі для кожного користувача (uid із AuthProvider).
        ChangeNotifierProxyProvider<AuthProvider, WardrobeProvider>(
          lazy: false,
          create: (_) => WardrobeProvider(ItemRepository(storage), storage),
          update: (_, auth, wardrobe) => wardrobe!..attachOwner(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, OutfitsProvider>(
          lazy: false,
          create: (_) => OutfitsProvider(OutfitRepository(storage)),
          update: (_, auth, outfits) => outfits!..attachOwner(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, PlannerProvider>(
          lazy: false,
          create: (_) => PlannerProvider(PlannedOutfitRepository(storage)),
          update: (_, auth, planner) => planner!..attachOwner(auth.uid),
        ),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(WeatherRepository(), storage),
        ),
      ],
      child: MaterialApp(
        title: 'Шафка',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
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
