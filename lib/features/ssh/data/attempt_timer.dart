import 'dart:async';

/// A timeout that can be paused. Every [start] grants the full duration again,
/// because each step after a question is a new exchange with the server.
class AttemptTimer {
  AttemptTimer(this._limit);

  final Duration _limit;
  final _expired = Completer<void>();
  Timer? _timer;

  Future<void> get expired => _expired.future;
  bool get hasExpired => _expired.isCompleted;

  void start() {
    _timer?.cancel();
    _timer = Timer(_limit, () {
      if (!hasExpired) _expired.complete();
    });
  }

  void pause() => _timer?.cancel();

  void dispose() => _timer?.cancel();
}
