// Pause repeated reads during transport outages. Never queue or replay writes.
class ReadBackoff {
  final _clock = Stopwatch()..start();
  final _failed = <String, int>{};
  final _until = <String, int>{};

  bool blocked(String origin) =>
      _clock.elapsedMilliseconds < (_until[origin] ?? 0);

  void failed(String origin) {
    if (blocked(origin)) return;
    final step = _failed[origin] ?? 0;
    _until[origin] = _clock.elapsedMilliseconds + (1000 << step);
    if (step < 3) _failed[origin] = step + 1;
  }

  void reached(String origin) {
    _failed.remove(origin);
    _until.remove(origin);
  }
}
