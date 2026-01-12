// lib/services/toast_serial.dart
class ToastSerial {
  static Future<void> _chain = Future.value();

  static void enqueue(Future<void> Function() task) {
    _chain = _chain.then((_) => task()).catchError((_) {});
  }
}
