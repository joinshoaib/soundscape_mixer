import 'dart:async';

import 'package:flutter/foundation.dart';

class SleepTimerService extends ChangeNotifier {
  Timer? _ticker;
  DateTime? _endTime;
  Duration _remaining = Duration.zero;

  Duration get remaining => _remaining;
  bool get isActive => _endTime != null && _remaining > Duration.zero;

  void start(Duration duration, {required VoidCallback onExpire}) {
    cancel();

    _endTime = DateTime.now().add(duration);
    _remaining = duration;

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _endTime!.difference(DateTime.now());
      if (left.isNegative) {
        _remaining = Duration.zero;
        _endTime = null;
        _ticker?.cancel();
        _ticker = null;
        notifyListeners();
        onExpire();
      } else {
        _remaining = left;
        notifyListeners();
      }
    });

    notifyListeners();
  }

  void cancel() {
    _ticker?.cancel();
    _ticker = null;
    _endTime = null;
    _remaining = Duration.zero;
    notifyListeners();
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  void resume({required VoidCallback onExpire}) {
    if (_remaining <= Duration.zero) return;
    _endTime = DateTime.now().add(_remaining);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _endTime!.difference(DateTime.now());
      if (left.isNegative) {
        _remaining = Duration.zero;
        _endTime = null;
        _ticker?.cancel();
        _ticker = null;
        notifyListeners();
        onExpire();
      } else {
        _remaining = left;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
