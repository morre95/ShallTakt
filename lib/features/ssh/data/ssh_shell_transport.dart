import 'dart:async';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';

import '../domain/remote_files.dart';
import '../domain/shell_transport.dart';
import 'sftp_files.dart';
import 'watched_socket.dart';

/// [ShellTransport] over an authenticated SSH connection.
class SshShellTransport implements ShellTransport {
  SshShellTransport({
    required this._client,
    required this._socket,
    required this._session,
    required Duration keepAlive,
  }) {
    _listen();
    if (keepAlive > Duration.zero) _startKeepAlive(keepAlive);
  }

  /// Long enough for a phone that has just woken up to get its network back.
  static const _checkTimeout = Duration(seconds: 10);

  final SSHClient _client;
  final WatchedSocket _socket;
  final SSHSession _session;
  final _output = StreamController<Uint8List>();
  final _done = Completer<ShellEnd>();
  Timer? _keepAliveTimer;

  @override
  Stream<Uint8List> get output => _output.stream;

  @override
  Future<ShellEnd> get done => _done.future;

  @override
  void write(Uint8List data) {
    if (!_done.isCompleted) _session.write(data);
  }

  @override
  void resize(int columns, int rows, int pixelWidth, int pixelHeight) {
    if (!_done.isCompleted) {
      _session.resizeTerminal(columns, rows, pixelWidth, pixelHeight);
    }
  }

  @override
  void checkAlive() => unawaited(_ping(_checkTimeout));

  @override
  Future<RemoteFiles> openFiles() => SftpFiles.open(_client);

  @override
  Future<void> close() async {
    _finish(ShellEnd.exited);
    _session.close();
    try {
      await _client.close().timeout(const Duration(seconds: 2));
    } on TimeoutException {
      _socket.destroy();
    }
  }

  void _listen() {
    // With a PTY the server merges stderr into stdout, but the protocol
    // allows both.
    final drained = Future.wait([
      for (final stream in [_session.stdout, _session.stderr])
        stream.forEach((data) {
          if (!_output.isClosed) _output.add(data);
        }),
    ]);
    // The channel can close before its last output has been read.
    Future<void> settle() => drained.timeout(const Duration(seconds: 1));
    _session.done.then((_) => settle()).whenComplete(_finishByStatus).ignore();
    _client.done.then((_) => settle()).whenComplete(_finishByStatus).ignore();
  }

  void _finishByStatus() {
    final hasExitStatus =
        _session.exitCode != null || _session.exitSignal != null;
    _finish(hasExitStatus ? ShellEnd.exited : ShellEnd.lost);
  }

  /// A connection that a phone lost by changing network looks open until
  /// something is sent. An unanswered ping ends it.
  void _startKeepAlive(Duration interval) =>
      _keepAliveTimer = Timer.periodic(interval, (_) => _ping(interval));

  Future<void> _ping(Duration timeout) async {
    if (_done.isCompleted) return;
    final answer = _client.ping();
    try {
      // On a slow network the answer can wait behind megabytes of a file.
      // Anything that arrives meanwhile is a sign of life too.
      await Future.doWhile(() async {
        try {
          await answer.timeout(timeout);
          return false;
        } on TimeoutException {
          if (_socket.silence >= timeout) rethrow;
          return true;
        }
      });
    } catch (_) {
      _finish(ShellEnd.lost);
    }
  }

  void _finish(ShellEnd end) {
    if (_done.isCompleted) return;
    _keepAliveTimer?.cancel();
    _done.complete(end);
    _output.close();
    if (end == ShellEnd.lost) _socket.destroy();
  }
}
