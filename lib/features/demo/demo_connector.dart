import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../ssh/domain/connection_failure.dart';
import '../ssh/domain/remote_files.dart';
import '../ssh/domain/shell_transport.dart';
import 'demo_files.dart';
import 'demo_shell.dart';

/// Opens a [DemoShell] through the same interface as a real connection. Does
/// not use the network or the local system.
class DemoConnector implements ShellConnector {
  const DemoConnector({this.stepDelay = const Duration(milliseconds: 350)});

  /// How long each state is shown before the next.
  final Duration stepDelay;

  @override
  Future<ShellTransport> connect(ShellRequest request) async {
    for (final stage in ConnectionStage.values) {
      request.onStage(stage);
      await Future<void>.delayed(stepDelay);
      if (request.cancel.isCancelled) {
        throw const ConnectionFailure(FailureKind.cancelled);
      }
    }
    return DemoTransport(columns: request.columns, rows: request.rows);
  }
}

class DemoTransport implements ShellTransport {
  DemoTransport({required int columns, required int rows}) {
    _shell = DemoShell(
      emit: _emit,
      onExit: () => _finish(ShellEnd.exited),
      onDrop: () => _finish(ShellEnd.lost),
    )..start(columns: columns, rows: rows);
  }

  late final DemoShell _shell;
  late final _files = DemoFiles();
  final _output = StreamController<Uint8List>();
  final _done = Completer<ShellEnd>();

  @override
  Stream<Uint8List> get output => _output.stream;

  @override
  Future<ShellEnd> get done => _done.future;

  @override
  void write(Uint8List data) {
    if (!_done.isCompleted) _shell.input(data);
  }

  @override
  void resize(int columns, int rows, int pixelWidth, int pixelHeight) {
    if (!_done.isCompleted) _shell.resize(columns, rows);
  }

  /// There is no connection that could have gone away.
  @override
  void checkAlive() {}

  @override
  Future<RemoteFiles> openFiles() async => _files;

  @override
  Future<void> close() async => _finish(ShellEnd.exited);

  void _emit(String text) {
    if (!_output.isClosed) _output.add(utf8.encode(text));
  }

  void _finish(ShellEnd end) {
    if (_done.isCompleted) return;
    _done.complete(end);
    _output.close();
  }
}
