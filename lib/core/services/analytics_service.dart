import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Обгортка над Firebase Analytics. Помилки аналітики ніколи не ламають застосунок.
class AnalyticsService {
  AnalyticsService._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: _analytics);

  static Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Analytics error: $e');
    }
  }

  static Future<void> logSignUp(String? userId) => _safe(() async {
        await _analytics.logSignUp(signUpMethod: 'email');
        await _analytics.setUserId(id: userId);
      });

  static Future<void> logLogin(String? userId) => _safe(() async {
        await _analytics.logLogin(loginMethod: 'email');
        await _analytics.setUserId(id: userId);
      });

  static Future<void> logLogout() => _safe(() async {
        await _analytics.logEvent(name: 'logout');
        await _analytics.setUserId(id: null);
      });

  static Future<void> logPasswordResetRequested() =>
      _safe(() => _analytics.logEvent(name: 'password_reset_requested'));

  static Future<void> logPasswordChanged() =>
      _safe(() => _analytics.logEvent(name: 'password_changed'));

  static Future<void> logProfileUpdated() =>
      _safe(() => _analytics.logEvent(name: 'profile_updated'));

  static Future<void> logScreen(String name) =>
      _safe(() => _analytics.logScreenView(screenName: name));
}
