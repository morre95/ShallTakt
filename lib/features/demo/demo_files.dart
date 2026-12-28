import 'dart:convert';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../ssh/domain/remote_files.dart';
import '../ssh/domain/shell_transport.dart';

/// The home folder of the demo, in memory. Changes last as long as the demo is
/// connected, and never reach the phone's own files.
class DemoFiles implements RemoteFiles {
  static const _home = '/home/demo';
  static const _folderAccess = 0x1ed; // rwxr-xr-x
  static const _fileAccess = 0x1a4; // rw-r--r--

  final Map<String, _Entry> _entries = {
    for (final (path, modified) in [
      ('/', DateTime(2025, 11, 3, 18, 40)),
      ('/home', DateTime(2025, 11, 3, 18, 40)),
      (_home, DateTime(2025, 12, 24, 9, 12)),
      ('$_home/backup', DateTime(2025, 12, 23, 21, 5)),
      ('$_home/webb', DateTime(2025, 12, 22, 11, 48)),
      ('$_home/webb/css', DateTime(2025, 12, 20, 14, 2)),
    ])
      path: _Entry(modified, _folderAccess),
    '$_home/.bash_logout': _Entry.text(
      DateTime(2025, 11, 3, 18, 40),
      _fileAccess,
      'clear\n',
    ),
    '$_home/deploy.sh': _Entry.text(
      DateTime(2025, 12, 19, 16, 27),
      _folderAccess,
      '#!/bin/sh\nset -e\necho "Nothing is deployed from the demo."\n',
    ),
    '$_home/notes.txt': _Entry.text(
      DateTime(2025, 12, 24, 9, 12),
      _fileAccess,
      'These files only exist in the demo.\n'
      'Download one, or upload one of your own.\n',
    ),
    '$_home/webb/index.html': _Entry.text(
      DateTime(2025, 12, 22, 11, 48),
      _fileAccess,
      '<!doctype html>\n<title>Demo</title>\n<h1>Hello</h1>\n',
    ),
  };

  @override
  Future<String> home() async => _home;

  @override
  Future<RemoteFolder> list(String path) async {
    if (!_find(path).isFolder) throw const FilesFailure(FilesError.other);
    return RemoteFolder(
      path: path,
      files: [
        for (final MapEntry(key: child, value: entry) in _entries.entries)
          if (child != path && p.posix.dirname(child) == path)
            RemoteFile(
              folder: path,
              name: p.posix.basename(child),
              kind: entry.isFolder
                  ? RemoteFileKind.folder
                  : RemoteFileKind.file,
              size: entry.contents?.length,
              modified: entry.modified,
              permissions: entry.permissions,
            ),
      ],
    );
  }

  _Entry _find(String path) =>
      _entries[path] ?? (throw const FilesFailure(FilesError.notFound));

  @override
  Future<bool> exists(String path) async => _entries.containsKey(path);

  @override
  Stream<Uint8List> read(String path) async* {
    yield _find(path).contents ?? (throw const FilesFailure(FilesError.other));
  }

  @override
  Future<void> write(
    String path,
    Stream<Uint8List> data, {
    required void Function(int bytes) onProgress,
    required void Function() onOverwrite,
    required CancelSignal cancel,
  }) async {
    final replaced = _entries[path];
    if (replaced?.isFolder ?? false) {
      throw const FilesFailure(FilesError.exists);
    }
    final contents = BytesBuilder();
    await for (final bytes in data) {
      if (cancel.isCancelled) throw const FilesFailure(FilesError.cancelled);
      contents.add(bytes);
      onProgress(contents.length);
    }
    _entries[path] = _Entry(
      DateTime.now(),
      replaced?.permissions ?? _fileAccess,
      contents.takeBytes(),
    );
  }

  @override
  Future<void> createFolder(String path) async {
    _mustBeFree(path);
    _entries[path] = _Entry(DateTime.now(), _folderAccess);
  }

  @override
  Future<void> rename(String from, String to) async {
    _find(from);
    _mustBeFree(to);
    final moved = [
      for (final path in _entries.keys)
        if (path == from || p.posix.isWithin(from, path)) path,
    ];
    for (final path in moved) {
      _entries[path.replaceRange(0, from.length, to)] = _entries.remove(path)!;
    }
  }

  void _mustBeFree(String path) {
    if (_entries.containsKey(path)) {
      throw const FilesFailure(FilesError.exists);
    }
  }

  @override
  Future<void> delete(RemoteFile file) async {
    _find(file.path);
    if (_entries.keys.any((path) => p.posix.isWithin(file.path, path))) {
      throw const FilesFailure(FilesError.notEmpty);
    }
    _entries.remove(file.path);
  }

  @override
  Future<void> close() async {}
}

/// A folder when it has no contents.
class _Entry {
  _Entry(this.modified, this.permissions, [this.contents]);

  _Entry.text(DateTime modified, int permissions, String text)
    : this(modified, permissions, utf8.encode(text));

  final DateTime modified;
  final int permissions;
  final Uint8List? contents;

  bool get isFolder => contents == null;
}
