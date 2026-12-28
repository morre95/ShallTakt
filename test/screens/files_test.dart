import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/design_system/components/buttons.dart';
import 'package:shelltakt/features/demo/demo_files.dart';
import 'package:shelltakt/features/files/presentation/file_tile.dart';
import 'package:shelltakt/features/files/presentation/transfer_bar.dart';
import 'package:shelltakt/features/ssh/domain/remote_files.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import '../support/app.dart';
import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  late FakeConnector connector;
  late FakeDocumentAccess documents;
  late FakeDeviceService device;

  setUp(() {
    connector = FakeConnector();
    documents = FakeDocumentAccess();
    device = FakeDeviceService();
  });

  /// Opens a terminal on a server that has the files of the demo.
  Future<TestApp> openTerminal(
    WidgetTester tester, {
    Size size = mediumPhone,
    double textScale = 1,
  }) async {
    final app = await TestApp.start(
      tester,
      size: size,
      textScale: textScale,
      connector: connector,
      documents: documents,
      device: device,
      connections: [buildProfile()],
    );
    await app.tapText('Hemservern');
    return app;
  }

  Future<void> chooseFiles(TestApp app) async {
    await app.tapTooltip(app.l10n.actionMore);
    await app.tapText(app.l10n.filesTitle);
  }

  Future<TestApp> openFiles(
    WidgetTester tester, {
    Size size = mediumPhone,
    double textScale = 1,
  }) async {
    final app = await openTerminal(tester, size: size, textScale: textScale);
    await chooseFiles(app);
    return app;
  }

  List<String> namesOf(WidgetTester tester) => [
    for (final tile in tester.widgetList<FileTile>(find.byType(FileTile)))
      tile.file.name,
  ];

  Future<void> openDetails(TestApp app, String name) =>
      app.tapTooltip(app.l10n.filesMore(name));

  group('browsing', () {
    testWidgets('starts in the home folder with folders first', (tester) async {
      await openFiles(tester);
      expect(find.text('/home/demo'), findsOneWidget);
      expect(namesOf(tester), [
        'backup',
        'webb',
        '.bash_logout',
        'deploy.sh',
        'notes.txt',
      ]);
    });

    testWidgets('goes into folders and back up', (tester) async {
      final app = await openFiles(tester);
      await app.tapText('webb');
      expect(find.text('/home/demo/webb'), findsOneWidget);
      expect(namesOf(tester), ['css', 'index.html']);

      await app.tapTooltip(app.l10n.filesUp);
      await app.tapTooltip(app.l10n.filesUp);
      expect(namesOf(tester), ['demo']);
    });

    testWidgets('back goes up to the home folder and then leaves', (
      tester,
    ) async {
      final app = await openFiles(tester);
      await app.tapText('webb');
      app.sendBack();
      await app.settle();
      expect(find.text('/home/demo'), findsOneWidget);
      app.sendBack();
      await app.settle();
      expect(find.byType(FileTile), findsNothing);
      expect(app.session.isConnected, isTrue);
    });

    testWidgets('says so when a folder is empty', (tester) async {
      final app = await openFiles(tester);
      await app.tapText('backup');
      expect(find.text(app.l10n.filesEmptyTitle), findsOneWidget);
    });

    testWidgets('stays in the folder when another one is closed', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      connector.last.files = () async =>
          _BrokenFiles(closedPath: '/home/demo/webb');
      await chooseFiles(app);
      await app.tapText('webb');
      expect(find.text(app.l10n.filesErrorDenied), findsOneWidget);
      expect(find.text('/home/demo'), findsOneWidget);
    });

    testWidgets('can try again when the server has no files', (tester) async {
      final app = await openTerminal(tester);
      connector.last.files = () async =>
          throw const FilesFailure(FilesError.unsupported);
      await chooseFiles(app);
      expect(find.text(app.l10n.filesErrorUnsupported), findsOneWidget);

      connector.last.files = () async => DemoFiles();
      await app.tapText(app.l10n.actionRetry);
      expect(find.text('/home/demo'), findsOneWidget);
    });

    testWidgets('gets new files after the session has reconnected', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      final lost = _BrokenFiles();
      connector.last.files = () async => lost;
      await chooseFiles(app);
      lost.isLost = true;
      await app.tapText('webb');
      expect(find.text(app.l10n.filesErrorDisconnected), findsOneWidget);

      connector.last.files = () async => DemoFiles();
      await app.tapText('webb');
      expect(find.text('/home/demo/webb'), findsOneWidget);
      expect(lost.isClosed, isTrue);
    });

    testWidgets('goes to the folder the user chose while a change was made', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      final slow = _BrokenFiles();
      connector.last.files = () async => slow;
      await chooseFiles(app);
      final picked = documents.picked = FakeDocument('photo.jpg', parts: ['1'])
        ..gate = Completer();
      await app.tapText(app.l10n.filesUpload);
      final reading = slow.listGate = Completer();
      await app.tapText('webb');
      picked.gate!.complete();
      await app.settle();
      reading.complete();
      await app.settle();
      expect(find.text('/home/demo/webb'), findsOneWidget);
    });

    testWidgets('is not offered without a connection', (tester) async {
      final app = await openTerminal(tester);
      connector.last.end(ShellEnd.exited);
      await app.settle();
      await app.tapTooltip(app.l10n.actionMore);
      expect(find.text(app.l10n.filesTitle), findsNothing);
    });
  });

  group('changing', () {
    testWidgets('creates a folder, but only with a name that works', (
      tester,
    ) async {
      final app = await openFiles(tester);
      await app.tapTooltip(app.l10n.filesNewFolder);
      await tester.enterText(find.byType(TextFormField), 'a/b');
      await app.settle();
      final create = find.widgetWithText(ShellTaktButton, app.l10n.filesCreate);
      expect(tester.widget<ShellTaktButton>(create).onPressed, isNull);

      await tester.enterText(find.byType(TextFormField), 'images');
      await app.settle();
      await app.tap(create);
      expect(namesOf(tester), contains('images'));
    });

    testWidgets('renames a file and explains a name that is taken', (
      tester,
    ) async {
      final app = await openFiles(tester);
      Future<void> renameTo(String name) async {
        await openDetails(app, 'notes.txt');
        await app.tapText(app.l10n.actionRename);
        await tester.enterText(find.byType(TextFormField), name);
        await app.settle();
        await app.tapText(app.l10n.actionSave);
      }

      await renameTo('deploy.sh');
      expect(find.text(app.l10n.filesErrorExists), findsOneWidget);
      expect(namesOf(tester), contains('notes.txt'));

      await renameTo('todo.txt');
      expect(namesOf(tester), contains('todo.txt'));
      expect(namesOf(tester), isNot(contains('notes.txt')));
    });

    testWidgets('creates a folder where the user asked for it', (tester) async {
      final app = await openTerminal(tester);
      final slow = _BrokenFiles();
      connector.last.files = () async => slow;
      await chooseFiles(app);
      final reading = slow.listGate = Completer();
      await app.tapText('webb');
      await app.tapTooltip(app.l10n.filesNewFolder);
      reading.complete();
      await app.settle();
      await tester.enterText(find.byType(TextFormField), 'images');
      await app.settle();
      await app.tapText(app.l10n.filesCreate);
      expect(await slow.exists('/home/demo/images'), isTrue);
    });

    testWidgets('asks before it deletes', (tester) async {
      final app = await openFiles(tester);
      await openDetails(app, 'notes.txt');
      await app.tapText(app.l10n.actionDelete);
      await app.tapText(app.l10n.actionCancel);
      expect(namesOf(tester), contains('notes.txt'));

      await openDetails(app, 'notes.txt');
      await app.tapText(app.l10n.actionDelete);
      await app.tapText(app.l10n.actionDelete);
      expect(namesOf(tester), isNot(contains('notes.txt')));
    });

    testWidgets('does not delete a folder with something in it', (
      tester,
    ) async {
      final app = await openFiles(tester);
      await openDetails(app, 'webb');
      await app.tapText(app.l10n.actionDelete);
      await app.tapText(app.l10n.actionDelete);
      expect(find.text(app.l10n.filesErrorNotEmpty), findsOneWidget);
      expect(namesOf(tester), contains('webb'));
    });
  });

  group('downloading', () {
    Future<void> download(TestApp app, String name) async {
      await openDetails(app, name);
      await app.tapText(app.l10n.filesDownload);
    }

    testWidgets('saves the file where the user chose', (tester) async {
      final app = await openFiles(tester);
      await download(app, 'notes.txt');
      final saved = documents.saved.single;
      expect(saved.name, 'notes.txt');
      expect(saved.text, startsWith('These files only exist'));
      expect(saved.isClosed, isTrue);
      expect(find.text(app.l10n.filesDownloaded('notes.txt')), findsOneWidget);
      expect(find.byType(TransferBar), findsNothing);
    });

    testWidgets('does nothing when the user backs out', (tester) async {
      documents.backsOut = true;
      final app = await openFiles(tester);
      await download(app, 'notes.txt');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('leaves no half file when the phone is full', (tester) async {
      final app = await openFiles(tester);
      documents.writeError = PlatformException(code: 'DOCUMENT_FAILED');
      await download(app, 'notes.txt');
      expect(documents.saved.single.isDiscarded, isTrue);
      expect(find.text(app.l10n.filesErrorPhone), findsOneWidget);
    });

    testWidgets('leaves no empty file when the connection is gone', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      final lost = _BrokenFiles();
      connector.last.files = () async => lost;
      await chooseFiles(app);
      lost.isLost = true;
      connector.last.files = () async =>
          throw const FilesFailure(FilesError.disconnected);
      await app.tapText('webb');
      await download(app, 'notes.txt');
      expect(documents.saved.single.isDiscarded, isTrue);
    });

    testWidgets('stops at once when it is cancelled', (tester) async {
      final app = await openTerminal(tester);
      final slow = _BrokenFiles()..gate = Completer();
      connector.last.files = () async => slow;
      await chooseFiles(app);
      await download(app, 'notes.txt');
      expect(find.byType(TransferBar), findsOneWidget);

      // The server still has not answered.
      await app.tapTooltip(app.l10n.filesCancelTransfer);
      expect(find.byType(TransferBar), findsNothing);
      expect(find.text(app.l10n.filesErrorCancelled), findsOneWidget);

      slow.gate!.complete();
      await app.settle();
      expect(documents.saved.single.isDiscarded, isTrue);
    });

    testWidgets('goes on when the user returns to the terminal', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      final slow = _BrokenFiles()..gate = Completer();
      connector.last.files = () async => slow;
      await chooseFiles(app);
      await download(app, 'notes.txt');
      app.sendBack();
      await app.settle();
      expect(slow.isClosed, isFalse);

      slow.gate!.complete();
      await app.settle();
      expect(documents.saved.single.isClosed, isTrue);
      expect(find.text(app.l10n.filesDownloaded('notes.txt')), findsOneWidget);
      expect(slow.isClosed, isTrue);
    });
  });

  group('uploading', () {
    testWidgets('shows how far it has come and lists the file', (tester) async {
      final app = await openFiles(tester);
      final picked = documents.picked = FakeDocument(
        'photo.jpg',
        parts: ['1234', '56'],
      )..gate = Completer();
      await app.tapText(app.l10n.filesUpload);
      expect(find.text(app.l10n.filesProgress('4 byte', '6 byte')), findsOne);
      expect(find.byType(FloatingActionButton), findsNothing);

      picked.gate!.complete();
      await app.settle();
      expect(namesOf(tester), contains('photo.jpg'));
      expect(find.text(app.l10n.filesUploaded('photo.jpg')), findsOneWidget);
      expect(picked.isClosed, isTrue);
    });

    testWidgets('puts the file in the folder where the user pressed', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      final slow = _BrokenFiles();
      connector.last.files = () async => slow;
      await chooseFiles(app);
      final reading = slow.listGate = Completer();
      await app.tapText('webb');
      documents
        ..pickGate = Completer()
        ..picked = FakeDocument('photo.jpg', parts: ['1']);
      await app.tapText(app.l10n.filesUpload);
      reading.complete();
      await app.settle();
      expect(find.text('/home/demo/webb'), findsOneWidget);
      documents.pickGate!.complete();
      await app.settle();
      expect(await slow.exists('/home/demo/photo.jpg'), isTrue);
      expect(await slow.exists('/home/demo/webb/photo.jpg'), isFalse);
    });

    testWidgets('is one at a time, from the moment a file is picked', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      final slow = _BrokenFiles()..existsGate = Completer();
      connector.last.files = () async => slow;
      await chooseFiles(app);
      documents.picked = FakeDocument('photo.jpg', parts: ['1']);
      await app.tapText(app.l10n.filesUpload);
      expect(find.text(app.l10n.filesUpload), findsNothing);
      await openDetails(app, 'notes.txt');
      expect(find.text(app.l10n.filesDownload), findsNothing);
      app.sendBack();
      await app.settle();

      slow.existsGate!.complete();
      await app.settle();
      expect(find.text(app.l10n.filesUpload), findsOneWidget);
    });

    testWidgets('lets go of the file when the server cannot be asked', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      final lost = _BrokenFiles();
      connector.last.files = () async => lost;
      await chooseFiles(app);
      lost.isLost = true;
      final picked = documents.picked = FakeDocument('photo.jpg', parts: ['1']);
      await app.tapText(app.l10n.filesUpload);
      expect(find.text(app.l10n.filesErrorDisconnected), findsOneWidget);
      expect(picked.isClosed, isTrue);
    });

    testWidgets('says so when it stopped halfway through the old file', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      connector.last.files = () async => _BrokenFiles(overwrites: true);
      await chooseFiles(app);
      documents.picked = FakeDocument('notes.txt', parts: ['1234', '56'])
        ..gate = Completer();
      await app.tapText(app.l10n.filesUpload);
      await app.tapText(app.l10n.filesReplace);
      await app.tapTooltip(app.l10n.filesCancelTransfer);
      expect(find.text(app.l10n.filesErrorIncomplete), findsOneWidget);
    });

    testWidgets('keeps the connection while the app is covered', (
      tester,
    ) async {
      final app = await openFiles(tester);
      expect(device.notificationTitle, isNull);
      documents.pickGate = Completer();
      final picked = documents.picked = FakeDocument('photo.jpg', parts: ['1'])
        ..gate = Completer();
      await app.tapText(app.l10n.filesUpload);
      expect(device.notificationTitle, isNotNull, reason: 'picking');
      documents.pickGate!.complete();
      await app.settle();
      expect(device.notificationTitle, isNotNull, reason: 'sending');
      picked.gate!.complete();
      await app.settle();
      expect(device.notificationTitle, isNull);
    });

    testWidgets('asks before it replaces a file', (tester) async {
      final app = await openTerminal(tester);
      final files = DemoFiles();
      connector.last.files = () async => files;
      await chooseFiles(app);
      final picked = documents.picked = FakeDocument(
        'notes.txt',
        parts: ['new'],
      );
      Future<int> size() async => (await files.list(
        '/home/demo',
      )).files.firstWhere((f) => f.name == 'notes.txt').size!;
      final before = await size();

      await app.tapText(app.l10n.filesUpload);
      await app.tapText(app.l10n.actionCancel);
      expect(await size(), before);
      expect(picked.isClosed, isTrue);

      await app.tapText(app.l10n.filesUpload);
      await app.tapText(app.l10n.filesReplace);
      expect(await size(), 3);
    });

    testWidgets('keeps a name from the phone inside the folder', (
      tester,
    ) async {
      final app = await openFiles(tester);
      documents.picked = FakeDocument('../../evil', parts: ['x']);
      await app.tapText(app.l10n.filesUpload);
      expect(namesOf(tester), contains('.._.._evil'));
    });
  });

  for (final (label, size, textScale) in [
    ('a small phone', smallPhone, 1.0),
    ('landscape', landscapePhone, 1.0),
    ('large text', smallPhone, 2.0),
  ]) {
    testWidgets('everything fits on $label', (tester) async {
      final app = await openFiles(tester, size: size, textScale: textScale);
      documents.picked = FakeDocument('photo.jpg', parts: ['1234', '56'])
        ..gate = Completer();
      await app.tapText(app.l10n.filesUpload);
      expect(find.byType(TransferBar), findsOneWidget);
      await openDetails(app, 'backup');
      expect(find.text(app.l10n.filesPermissions), findsOneWidget);
    });
  }

  testWidgets('the demo has files too', (tester) async {
    final app = await TestApp.start(tester);
    await app.openDemo();
    await chooseFiles(app);
    expect(find.text('/home/demo'), findsOneWidget);
  });
}

/// The demo's files on a server that has trouble.
class _BrokenFiles extends DemoFiles {
  _BrokenFiles({this.closedPath, this.overwrites = false});

  final String? closedPath;

  /// Whether a file cannot be replaced, only its contents.
  final bool overwrites;
  bool isLost = false;
  bool isClosed = false;

  /// Holds what is read until it completes.
  Completer<void>? gate;

  /// Hold these answers until they complete.
  Completer<void>? listGate;
  Completer<void>? existsGate;

  @override
  Future<RemoteFolder> list(String path) async {
    await listGate?.future;
    if (isLost) throw const FilesFailure(FilesError.disconnected);
    if (path == closedPath) throw const FilesFailure(FilesError.denied);
    return super.list(path);
  }

  @override
  Future<bool> exists(String path) async {
    await existsGate?.future;
    if (isLost) throw const FilesFailure(FilesError.disconnected);
    return super.exists(path);
  }

  @override
  Future<void> write(
    String path,
    Stream<Uint8List> data, {
    required void Function(int bytes) onProgress,
    required void Function() onOverwrite,
    required CancelSignal cancel,
  }) {
    if (overwrites) onOverwrite();
    return super.write(
      path,
      data,
      onProgress: onProgress,
      onOverwrite: onOverwrite,
      cancel: cancel,
    );
  }

  @override
  Stream<Uint8List> read(String path) async* {
    await gate?.future;
    yield* super.read(path);
  }

  @override
  Future<void> close() async => isClosed = true;
}
