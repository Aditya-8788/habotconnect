import 'dart:async';

import 'package:clock/clock.dart';

import 'friction_event.dart';

typedef FrictionListener = void Function(FrictionEvent event);

class FrictionTracker {
  FrictionTracker({required this.threshold, this.listener, DateTime Function()? now})
      : _now = now ?? _nowFromClock;

  final Duration threshold;
  final FrictionListener? listener;
  final DateTime Function() _now;

  static DateTime _nowFromClock() => clock.now();

  Timer? _timer;
  String? _activeField;

  void markInteraction({required String fieldId}) {
    _activeField = fieldId;
    final startedAt = _now();
    _timer?.cancel();
    _timer = Timer(threshold, () {
      if (_activeField != fieldId) return;
      listener?.call(
        FrictionEvent(
          fieldId: fieldId,
          stallDuration: _now().difference(startedAt),
          at: _now(),
        ),
      );
    });
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}