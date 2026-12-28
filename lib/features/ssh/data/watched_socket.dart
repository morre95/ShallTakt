import 'dart:async';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';

/// Knows how long the server has been silent.
class WatchedSocket implements SSHSocket {
  WatchedSocket(this._socket);

  final SSHSocket _socket;
  final _silence = Stopwatch()..start();

  Duration get silence => _silence.elapsed;

  @override
  late final Stream<Uint8List> stream = _socket.stream.map((data) {
    _silence.reset();
    return data;
  });

  @override
  StreamSink<List<int>> get sink => _socket.sink;

  @override
  Future<void> get done => _socket.done;

  @override
  Future<void> close() => _socket.close();

  @override
  void destroy() => _socket.destroy();

  @override
  Future<void> flush() => _socket.flush();
}
