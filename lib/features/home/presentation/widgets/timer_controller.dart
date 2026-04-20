class TimerController {
  final String id;
  final int timeoutSeconds;
  DateTime _startedAt;
  bool _running;

  TimerController({
    required this.id,
    required this.timeoutSeconds,
    DateTime? startedAt,
  }) : _startedAt = startedAt ?? DateTime.now(),
       _running = true;

  void startAt(DateTime at) {
    _startedAt = at;
    _running = true;
  }

  void stop() {
    _running = false;
  }

  /// remaining seconds (floor), never negative
  int get remaining {
    if (!_running) return 0;
    final elapsed = DateTime.now().difference(_startedAt).inSeconds;
    final left = timeoutSeconds - elapsed;
    return left > 0 ? left : 0;
  }

  bool get isExpired => remaining == 0;
}
