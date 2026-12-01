import 'dart:async';

/// Owns the sleep-timer [Timer] so the playback controller only deals with
/// the resulting end time and the "time is up" callback.
class SleepTimerController {
  Timer? _timer;
  DateTime? _endsAt;

  /// When the timer fires, or null if inactive.
  DateTime? get endsAt => _endsAt;
  bool get isActive => _timer != null;

  /// (Re)starts the timer; [onElapsed] runs once after [duration].
  /// Returns the end time.
  DateTime start(Duration duration, void Function() onElapsed) {
    cancel();
    final ends = DateTime.now().add(duration);
    _endsAt = ends;
    _timer = Timer(duration, () {
      _timer = null;
      _endsAt = null;
      onElapsed();
    });
    return ends;
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _endsAt = null;
  }
}
