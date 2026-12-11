/// Простий локальний генератор ідентифікаторів (до переходу на Firestore doc id).
class IdGenerator {
  IdGenerator._();

  static int _counter = 0;

  static String next() =>
      '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${(_counter++).toRadixString(36)}';
}
