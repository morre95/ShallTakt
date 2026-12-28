// Runs against a real OpenSSH server. Started by tool/ssh_check.sh, which
// makes the server and an empty folder for it to share.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/editor/application/command_editor_controller.dart';
import 'package:shelltakt/features/editor/application/draft_completer.dart';
import 'package:shelltakt/features/ssh/domain/remote_files.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import 'support.dart';

final shared = Directory('${fromScript('SSH_CHECK_DIR')}/files');

Matcher failsWithFiles(FilesError error) =>
    throwsA(isA<FilesFailure>().having((f) => f.error, 'error', error));

void main() {
  late SshHarness ssh;
  late ShellTransport transport;
  late RemoteFiles files;

  setUp(() async {
    ssh = SshHarness();
    transport = await ssh.connect(
      port: int.parse(fromScript('SSH_CHECK_PORT')),
      username: fromScript('SSH_CHECK_USER'),
      keyName: 'ed25519',
    );
    files = await transport.openFiles();
  });
  tearDown(() async {
    await files.close();
    await ssh.close();
    for (final entry in shared.listSync(followLinks: false)) {
      if (entry is Directory) Process.runSync('chmod', ['700', entry.path]);
      entry.deleteSync(recursive: true);
    }
  });

  String pathOf(String name) => '${shared.path}/$name';
  File place(String name, [String text = 'text']) =>
      File(pathOf(name))..writeAsStringSync(text);
  String accessOf(String name) =>
      FileStat.statSync(pathOf(name)).modeString().replaceAll('(suid) ', '');
  List<String> namesInFolder() => [
    for (final entry in shared.listSync(followLinks: false))
      entry.path.split('/').last,
  ];

  Future<void> upload(
    String name,
    Stream<Uint8List> data, {
    CancelSignal? cancel,
    void Function(int bytes)? onProgress,
    void Function()? onOverwrite,
  }) => files.write(
    pathOf(name),
    data,
    onProgress: onProgress ?? (_) {},
    onOverwrite: onOverwrite ?? () => fail('the old file was not safe'),
    cancel: cancel ?? CancelSignal(),
  );
  Stream<Uint8List> textStream(String text) => Stream.value(utf8.encode(text));

  Future<Map<String, RemoteFile>> list([String? path]) async => {
    for (final file in (await files.list(path ?? shared.path)).files)
      file.name: file,
  };

  test('Tab completes a draft with names from the server', () async {
    place('my notes.txt');
    Directory(pathOf('sub')).createSync();
    final editor = CommandEditorController();
    final completer = DraftCompleter(
      editor,
      openFiles: transport.openFiles,
      shellFolder: () => shared.path,
    );
    addTearDown(() {
      completer.dispose();
      editor.dispose();
    });
    Future<String> tabIn(String draft) async {
      editor.replaceAll(draft);
      await completer.complete(() async => const []);
      return editor.text.text;
    }

    expect(await tabIn('cat ~/my'), r'cat ~/my\ notes.txt ');
    expect(await tabIn("cat '${shared.path}/m"), endsWith("/my notes.txt' "));
    expect(await tabIn('ls s'), 'ls sub/');
    await tabIn('ls ~/nowhere/x');
    expect(completer.state, isA<CompletionNotFound>());
  });

  group('a folder', () {
    test('is the one the server starts in', () async {
      expect(await files.home(), shared.resolveSymbolicLinksSync());
    });

    test('tells files, folders and other things apart', () async {
      place('notes.txt', 'twelve bytes');
      Process.runSync('chmod', ['640', pathOf('notes.txt')]);
      Directory(pathOf('sub')).createSync();
      Process.runSync('mkfifo', [pathOf('pipe')]);

      final found = await list();
      expect(found.keys, unorderedEquals(['notes.txt', 'sub', 'pipe']));
      expect(found['notes.txt']!.kind, RemoteFileKind.file);
      expect(found['notes.txt']!.size, 12);
      expect(found['notes.txt']!.permissions, 0x1a0);
      expect(
        found['notes.txt']!.modified!.difference(DateTime.now()).inMinutes,
        0,
      );
      expect(found['sub']!.kind, RemoteFileKind.folder);
      expect(found['pipe']!.kind, RemoteFileKind.special);
    });

    test('shows what a link leads to', () async {
      Directory(pathOf('sub')).createSync();
      Link(pathOf('to folder')).createSync(pathOf('sub'));
      Link(pathOf('to nothing')).createSync(pathOf('missing'));

      final found = await list();
      expect(found['to folder']!.isFolder, isTrue);
      expect(found['to folder']!.isLink, isTrue);
      expect(found['to nothing'], isNotNull);
    });

    test('that is very large is cut short', () async {
      for (var i = 0; i < 5100; i++) {
        File(pathOf('$i')).createSync();
      }
      final folder = await files.list(shared.path);
      expect(folder.files, hasLength(5000));
      expect(folder.isComplete, isFalse);
    });

    test('that is closed or missing gives a reason', () async {
      Directory(pathOf('closed')).createSync();
      Process.runSync('chmod', ['000', pathOf('closed')]);
      await expectLater(
        files.list(pathOf('closed')),
        failsWithFiles(FilesError.denied),
      );
      await expectLater(
        files.list(pathOf('missing')),
        failsWithFiles(FilesError.notFound),
      );
    });
  });

  group('a transfer', () {
    test('brings a large file there and back unchanged', () async {
      final random = Random(1);
      final contents = Uint8List.fromList(
        List.generate(3 << 20, (_) => random.nextInt(256)),
      );
      final progress = <int>[];
      await upload(
        'large',
        Stream.fromIterable([
          for (var i = 0; i < contents.length; i += 64 << 10)
            Uint8List.sublistView(contents, i, i + (64 << 10)),
        ]),
        onProgress: progress.add,
      );
      expect(File(pathOf('large')).readAsBytesSync(), contents);
      expect(progress.last, contents.length);
      expect(namesInFolder(), ['large']);

      final back = BytesBuilder();
      await files.read(pathOf('large')).forEach(back.add);
      expect(back.takeBytes(), contents);
    });

    test('handles an empty file', () async {
      await upload('empty', const Stream.empty());
      expect(File(pathOf('empty')).lengthSync(), 0);
      expect(await files.read(pathOf('empty')).toList(), isEmpty);
    });

    test('keeps the permissions of a file it replaces', () async {
      place('secret');
      Process.runSync('chmod', ['700', pathOf('secret')]);
      await upload('secret', textStream('new'));
      expect(File(pathOf('secret')).readAsStringSync(), 'new');
      expect(accessOf('secret'), 'rwx------');
    });

    test('through a link changes the file and keeps the link', () async {
      place('original');
      Link(pathOf('link')).createSync(pathOf('original'));
      await upload('link', textStream('new'));
      expect(FileSystemEntity.isLinkSync(pathOf('link')), isTrue);
      expect(File(pathOf('original')).readAsStringSync(), 'new');
    });

    test('keeps the owner of a file that belongs to someone else', () async {
      place('theirs', 'something longer');
      Process.runSync('chmod', ['666', pathOf('theirs')]);
      final given = Process.runSync('unshare', [
        '--map-root-user',
        '--map-auto',
        'chown',
        '5:5',
        pathOf('theirs'),
      ]);
      if (given.exitCode != 0) {
        return markTestSkipped('This computer cannot give a file away.');
      }
      String ownerOf(String name) =>
          Process.runSync('stat', ['-c', '%u:%g', pathOf(name)]).stdout
              as String;
      final owner = ownerOf('theirs');

      var overwrites = 0;
      await upload(
        'theirs',
        textStream('new'),
        onOverwrite: () => overwrites++,
      );
      expect(File(pathOf('theirs')).readAsStringSync(), 'new');
      expect(ownerOf('theirs'), owner);
      expect(overwrites, 1);
      expect(namesInFolder(), ['theirs']);
    });

    test('replaces a file in a folder that takes no new ones', () async {
      Directory(pathOf('closed')).createSync();
      place('closed/file', 'something longer');
      Process.runSync('chmod', ['555', pathOf('closed')]);
      await expectLater(
        upload(
          'closed/file',
          textStream('new'),
          cancel: CancelSignal()..cancel(),
        ),
        failsWithFiles(FilesError.cancelled),
      );
      expect(
        File(pathOf('closed/file')).readAsStringSync(),
        'something longer',
      );

      var overwrites = 0;
      await upload(
        'closed/file',
        textStream('new'),
        onOverwrite: () => overwrites++,
      );
      expect(File(pathOf('closed/file')).readAsStringSync(), 'new');
      expect(overwrites, 1);

      Process.runSync('chmod', ['444', pathOf('closed/file')]);
      await expectLater(
        upload('closed/file', textStream('newer')),
        failsWithFiles(FilesError.denied),
      );
      expect(File(pathOf('closed/file')).readAsStringSync(), 'new');
    });

    test('that is cancelled leaves the old file alone', () async {
      place('file', 'old');
      final cancel = CancelSignal();
      Stream<Uint8List> endless() async* {
        while (true) {
          yield Uint8List(64 << 10);
        }
      }

      await expectLater(
        upload(
          'file',
          endless(),
          cancel: cancel,
          onProgress: (_) => cancel.cancel(),
        ),
        failsWithFiles(FilesError.cancelled),
      );
      expect(File(pathOf('file')).readAsStringSync(), 'old');
      // The part is removed in the background.
      await files.home();
      expect(namesInFolder(), ['file']);
    });

    test('that fails on the phone leaves nothing behind', () async {
      await expectLater(
        upload('file', Stream.error(const FormatException())),
        throwsA(isA<FilesFailure>()),
      );
      await files.home();
      expect(namesInFolder(), isEmpty);
    });

    test('never writes through a link that waits for it', () async {
      place('victim', 'untouched');
      Link(pathOf('.file.shelltakt.part')).createSync(pathOf('victim'));
      await upload('file', textStream('new'));
      expect(File(pathOf('victim')).readAsStringSync(), 'untouched');
      expect(File(pathOf('file')).readAsStringSync(), 'new');
    });

    test('does not put a file in place of a folder', () async {
      Directory(pathOf('sub')).createSync();
      await expectLater(
        upload('sub', textStream('new')),
        failsWithFiles(FilesError.exists),
      );
    });

    test(
      'of a missing file gives a reason',
      () => expectLater(
        files.read(pathOf('missing')).toList(),
        failsWithFiles(FilesError.notFound),
      ),
    );

    test('leaves the shell free to work', () async {
      final reader = Reader(transport);
      await reader.until(r'check$ ');
      final sending = upload(
        'large',
        Stream.fromIterable(List.generate(64, (_) => Uint8List(64 << 10))),
      );
      expect(await reader.run('echo still here', 'still here\r\n'), isNotEmpty);
      await sending;
    });
  });

  group('a server that cannot replace in one step', () {
    // Read by the server when it starts sharing files.
    final options = File('${fromScript('SSH_CHECK_DIR')}/sftp_options');

    setUp(() async {
      options.writeAsStringSync('-P posix-rename');
      await files.close();
      files = await transport.openFiles();
    });
    tearDown(options.deleteSync);

    test('still gets the new file', () async {
      place('file', 'old');
      await upload('file', textStream('new'));
      expect(File(pathOf('file')).readAsStringSync(), 'new');
      expect(namesInFolder(), ['file']);

      await upload('another', textStream('text'));
      expect(namesInFolder(), unorderedEquals(['file', 'another']));
    });
  });

  group('a name that is not UTF-8', () {
    test('is explained instead of called missing', () async {
      Process.runSync('sh', [
        '-c',
        r'''printf text >"$1/$(printf 'caf\351')" ''',
        'sh',
        shared.path,
      ]);
      final file = (await list()).values.single;
      expect(file.name, 'caf\ufffd');
      final failsWithName = failsWithFiles(FilesError.unreadableName);
      await expectLater(files.read(file.path).toList(), failsWithName);
      await expectLater(files.delete(file), failsWithName);
      await expectLater(files.rename(file.path, pathOf('cafe')), failsWithName);
    });
  });

  group('a change', () {
    test('never replaces what is there', () async {
      place('a', 'a');
      place('b', 'b');
      await expectLater(
        files.rename(pathOf('a'), pathOf('b')),
        failsWithFiles(FilesError.exists),
      );
      await expectLater(
        files.createFolder(pathOf('a')),
        failsWithFiles(FilesError.exists),
      );
      expect(File(pathOf('b')).readAsStringSync(), 'b');
    });

    test('creates, renames and removes', () async {
      await files.createFolder(pathOf('new'));
      await files.rename(pathOf('new'), pathOf('renamed'));
      expect(await files.exists(pathOf('renamed')), isTrue);
      await files.delete((await list())['renamed']!);
      expect(namesInFolder(), isEmpty);
    });

    test('only removes folders that are empty', () async {
      Directory(pathOf('full')).createSync();
      place('full/file');
      await expectLater(
        files.delete((await list())['full']!),
        failsWithFiles(FilesError.notEmpty),
      );
      expect(File(pathOf('full/file')).existsSync(), isTrue);
    });

    test('removes a link and not the folder it leads to', () async {
      Directory(pathOf('sub')).createSync();
      Link(pathOf('link')).createSync(pathOf('sub'));
      await files.delete((await list())['link']!);
      expect(namesInFolder(), ['sub']);
    });
  });

  test('files end with the session', () async {
    await transport.close();
    await expectLater(
      files.list(shared.path),
      failsWithFiles(FilesError.disconnected),
    );
  });

  test('a server without SFTP says so', () async {
    ssh.interactor.passwords = [fromScript('SSH_LOGIN_PASSWORD')];
    final other = await ssh.connect(
      port: int.parse(fromScript('SSH_LOGIN_PORT')),
      username: 'password',
    );
    await expectLater(
      other.openFiles(),
      failsWithFiles(FilesError.unsupported),
    );
  });
}
