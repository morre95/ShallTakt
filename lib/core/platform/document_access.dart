import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A file on the phone that the user has picked.
abstract interface class PickedDocument {
  String get name;

  /// Null when the app that holds the file does not say.
  int? get size;
  Stream<Uint8List> read();
  Future<void> close();
}

/// A new file on the phone, where the user chose to put it.
abstract interface class NewDocument {
  Future<void> write(Uint8List bytes);
  Future<void> close();

  /// Removes what has been written.
  Future<void> discard();
}

/// Files on the phone, through the system's own picker. The app can only reach
/// what the user picks, so it needs no permission. Errors are
/// [PlatformException]s.
abstract interface class DocumentAccess {
  /// Null when the user backs out.
  Future<PickedDocument?> pick();

  /// Null when the user backs out.
  Future<NewDocument?> create(String suggestedName);
}

const _channel = MethodChannel('app.shelltakt.mobile/documents');

/// Talks to `Documents.kt`. Passes the contents on piece by piece, so a file
/// does not have to fit in memory.
class MethodChannelDocumentAccess implements DocumentAccess {
  const MethodChannelDocumentAccess();

  @override
  Future<PickedDocument?> pick() async {
    final picked = await _channel.invokeMapMethod<String, Object?>('pick');
    return picked == null
        ? null
        : _PickedDocument(
            picked['id']! as int,
            picked['name']! as String,
            picked['size'] as int?,
          );
  }

  @override
  Future<NewDocument?> create(String suggestedName) async {
    final id = await _channel.invokeMethod<int>('create', suggestedName);
    return id == null ? null : _NewDocument(id);
  }
}

class _PickedDocument implements PickedDocument {
  const _PickedDocument(this._id, this.name, this.size);

  final int _id;
  @override
  final String name;
  @override
  final int? size;

  @override
  Stream<Uint8List> read() async* {
    while (true) {
      final bytes = await _channel.invokeMethod<Uint8List>('read', _id);
      if (bytes == null) return;
      yield bytes;
    }
  }

  @override
  Future<void> close() => _channel.invokeMethod('close', _id);
}

class _NewDocument implements NewDocument {
  const _NewDocument(this._id);

  final int _id;

  @override
  Future<void> write(Uint8List bytes) =>
      _channel.invokeMethod('write', {'id': _id, 'bytes': bytes});

  @override
  Future<void> close() => _channel.invokeMethod('close', _id);

  @override
  Future<void> discard() => _channel.invokeMethod('discard', _id);
}

/// Null where the native side is not implemented yet (iOS).
final documentAccessProvider = Provider<DocumentAccess?>(
  (ref) => Platform.isAndroid ? const MethodChannelDocumentAccess() : null,
);
