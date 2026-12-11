import 'package:flutter/foundation.dart';

enum LoadStatus { idle, loading, ready, error }

/// ChangeNotifier, який безпечно ігнорує сповіщення після dispose
/// (асинхронні операції можуть завершитись пізніше за провайдера).
class SafeNotifier extends ChangeNotifier {
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
