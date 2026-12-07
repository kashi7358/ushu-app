import 'dart:async';
import 'package:flutter/foundation.dart';

/// Prevents multiple rapid clicks on buttons (throttling)
class Throttler {
  final int milliseconds;
  int _lastActionTime = 0;

  Throttler({this.milliseconds = 650});

  bool run(VoidCallback action) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastActionTime > milliseconds) {
      _lastActionTime = now;
      action();
      return true;
    }
    return false;
  }
}

/// Delays execution until user stops typing (e.g. search bars)
class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({this.milliseconds = 400});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}
