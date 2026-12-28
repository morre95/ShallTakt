import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/design_system/components/buttons.dart';
import 'package:shelltakt/design_system/components/form_fields.dart';
import 'package:shelltakt/features/connections/domain/connection_profile_x.dart';
import 'package:shelltakt/app/router.dart';
import 'package:shelltakt/core/navigation/routes.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/features/connections/presentation/connection_card.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/terminal/presentation/terminal_screen.dart';

import '../support/app.dart';
import '../support/builders.dart';
import '../support/fakes.dart';

Finder field(String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byType(ShellTaktTextField),
  ),
  matching: find.byType(EditableText),
);

void main() {
  final home = buildProfile();
  final work = buildProfile(
    id: 'work',
    name: 'Jobbet',
    host: '10.0.0.4',
    username: 'deploy',
  );

  Finder menuOf(String name) => find.descendant(
    of: find.ancestor(
      of: find.text(name),
      matching: find.byType(ConnectionCard),
    ),
    matching: find.byIcon(Icons.adaptive.more),
  );

  testWidgets('offers a first step when nothing is saved', (tester) async {
    final app = await TestApp.start(tester);
    expect(find.text(app.l10n.connectionsEmptyTitle), findsOneWidget);
    expect(find.text(app.l10n.connectionsDemo), findsOneWidget);
  });

  group('the list', () {
    testWidgets('finds connections by host', (tester) async {
      final app = await TestApp.start(tester, connections: [home, work]);
      await tester.enterText(find.byType(EditableText), '10.0');
      await app.settle();
      expect(find.text('Jobbet'), findsOneWidget);
      expect(find.text('Hemservern'), findsNothing);
    });

    testWidgets('explains an empty search', (tester) async {
      final app = await TestApp.start(tester, connections: [home]);
      await tester.enterText(find.byType(EditableText), 'finns inte');
      await app.settle();
      expect(find.text(app.l10n.connectionsNoMatchTitle), findsOneWidget);
    });

    testWidgets('filters favorites', (tester) async {
      final app = await TestApp.start(
        tester,
        connections: [home.copyWith(isFavorite: true), work],
      );
      await app.tapText(app.l10n.connectionsFilterFavorites);
      expect(find.text('Hemservern'), findsOneWidget);
      expect(find.text('Jobbet'), findsNothing);
    });

    testWidgets('deletes only after a confirmation', (tester) async {
      final app = await TestApp.start(tester, connections: [home, work]);
      await app.tap(menuOf('Jobbet'));
      await app.tapText(app.l10n.actionDelete);
      expect(
        find.text(app.l10n.connectionDeleteTitle('Jobbet')),
        findsOneWidget,
      );
      await app.tapText(app.l10n.actionCancel);
      expect(find.text('Jobbet'), findsOneWidget);

      await app.tap(menuOf('Jobbet'));
      await app.tapText(app.l10n.actionDelete);
      await app.tapText(app.l10n.actionDelete);
      expect(find.text('Jobbet'), findsNothing);
      expect(find.text('Hemservern'), findsOneWidget);
    });

    testWidgets('keeps a connection whose password stays behind', (
      tester,
    ) async {
      final store = MemorySecureStore()..refusesToDelete = true;
      final app = await TestApp.start(
        tester,
        connections: [home],
        secureStore: store,
      );
      await app.tapText('Hemservern');
      app.sendBack();
      await app.settle();
      await app.tap(menuOf('Hemservern'));
      await app.tapText(app.l10n.actionDelete);
      await app.tapText(app.l10n.actionDelete);
      expect(find.text(app.l10n.errorSecretNotDeleted), findsOneWidget);
      expect(find.byType(ConnectionCard), findsOneWidget);
      expect(app.session.isConnected, isTrue);
    });

    testWidgets('duplicates a connection', (tester) async {
      final app = await TestApp.start(tester, connections: [home]);
      await app.tap(menuOf('Hemservern'));
      await app.tapText(app.l10n.actionDuplicate);
      expect(
        find.text(app.l10n.connectionCopyName('Hemservern')),
        findsOneWidget,
      );
    });

    testWidgets('shows an open session and returns to it', (tester) async {
      final app = await TestApp.start(tester, connections: [home]);
      await app.tapText('Hemservern');
      final session = app.session;
      app.sendBack();
      await app.settle();
      expect(find.text(app.l10n.statusConnected), findsOneWidget);
      await app.tapText('Hemservern');
      expect(app.session, same(session));
    });
  });

  group('the form', () {
    testWidgets('explains what is missing', (tester) async {
      final app = await TestApp.start(tester);
      await app.tapText(app.l10n.connectionsNew);
      await tester.enterText(field(app.l10n.formPort), '70000');
      await app.tapText(app.l10n.actionSave);
      expect(find.text(app.l10n.validationHost), findsOneWidget);
      expect(find.text(app.l10n.validationPort), findsOneWidget);
      expect(find.text(app.l10n.validationRequired), findsOneWidget);
    });

    testWidgets('keeps the password in secure storage only', (tester) async {
      final store = MemorySecureStore();
      final app = await TestApp.start(tester, secureStore: store);
      await app.tapText(app.l10n.connectionsNew);
      await tester.enterText(field(app.l10n.formHost), 'home.example.org');
      await tester.enterText(field(app.l10n.formUsername), 'alex');
      await tester.enterText(find.byType(EditableText).at(4), 'hunter2');
      await app.tapText(app.l10n.formSavePassword);
      await app.tapText(app.l10n.actionSave);

      final saved = await app.savedConnections();
      expect(saved.single.name, 'home.example.org');
      expect(saved.single.toJson().values, isNot(contains('hunter2')));
      expect(store.values.values, ['hunter2']);
    });

    testWidgets('does not store a password unless asked to', (tester) async {
      final store = MemorySecureStore();
      final app = await TestApp.start(tester, secureStore: store);
      await app.tapText(app.l10n.connectionsNew);
      await tester.enterText(field(app.l10n.formHost), 'home.example.org');
      await tester.enterText(field(app.l10n.formUsername), 'alex');
      await tester.enterText(find.byType(EditableText).at(4), 'hunter2');
      await app.tapText(app.l10n.actionSave);
      expect(store.values, isEmpty);
    });

    testWidgets('saves once and closes once after two taps', (tester) async {
      final app = await TestApp.start(tester);
      await app.tapText(app.l10n.connectionsNew);
      await tester.enterText(field(app.l10n.formHost), 'home.example.org');
      await tester.enterText(field(app.l10n.formUsername), 'alex');
      final release = app.holdDatabase();
      await app.tapText(app.l10n.actionSave);
      await app.tapText(app.l10n.actionSave);
      await release();
      expect(find.byType(ConnectionCard), findsOneWidget);
    });

    testWidgets('can be saved again after an error', (tester) async {
      final store = MemorySecureStore()..refusesToWrite = '';
      final app = await TestApp.start(tester, secureStore: store);
      await app.tapText(app.l10n.connectionsNew);
      await tester.enterText(field(app.l10n.formHost), 'home.example.org');
      await tester.enterText(field(app.l10n.formUsername), 'alex');
      await tester.enterText(find.byType(EditableText).at(4), 'hunter2');
      await app.tapText(app.l10n.formSavePassword);
      await app.tapText(app.l10n.actionSave);
      expect(find.text(app.l10n.errorSecureStorage), findsOneWidget);

      store.refusesToWrite = null;
      await app.tapText(app.l10n.actionSave);
      expect(find.byType(ConnectionCard), findsOneWidget);
      expect(store.values.values, ['hunter2']);
    });

    testWidgets('asks before unsaved changes are lost', (tester) async {
      final app = await TestApp.start(tester);
      await app.tapText(app.l10n.connectionsNew);
      await tester.enterText(field(app.l10n.formHost), 'home');
      app.sendBack();
      await app.settle();
      expect(find.text(app.l10n.formUnsavedTitle), findsOneWidget);
      await app.tapText(app.l10n.formUnsavedKeep);
      expect(find.text(app.l10n.formNewTitle), findsOneWidget);
    });

    testWidgets('tests a connection without saving it', (tester) async {
      final connector = FakeConnector([
        const ConnectionFailure(FailureKind.refused),
      ]);
      final app = await TestApp.start(tester, connector: connector);
      await app.tapText(app.l10n.connectionsNew);
      await tester.enterText(field(app.l10n.formHost), 'home.example.org');
      await tester.enterText(field(app.l10n.formUsername), 'alex');
      await app.tapText(app.l10n.formTest);
      expect(
        find.text(app.l10n.failureRefused('home.example.org', 22)),
        findsOneWidget,
      );
      await app.tapText(app.l10n.formTest);
      expect(connector.last.isClosed, isTrue);
      expect(find.byType(ConnectionCard), findsNothing);
    });
  });

  testWidgets('quick connect opens a terminal without saving', (tester) async {
    final connector = FakeConnector();
    final app = await TestApp.start(tester, connector: connector);
    await app.tapText(app.l10n.connectionsQuick);
    await tester.enterText(find.byType(EditableText), 'alex@10.0.0.4:2222');
    await app.tapText(app.l10n.connectionActionConnect);
    expect(connector.requests.single.profile.address, 'alex@10.0.0.4:2222');
    final saved = await app.savedConnections();
    expect(saved, isEmpty);
  });

  testWidgets('quick connect saves and connects once after two taps', (
    tester,
  ) async {
    final connector = FakeConnector();
    final app = await TestApp.start(tester, connector: connector);
    await app.tapText(app.l10n.connectionsQuick);
    await tester.enterText(find.byType(EditableText), 'alex@10.0.0.4');
    await app.tapText(app.l10n.quickSave);
    final release = app.holdDatabase();
    await app.tapText(app.l10n.connectionActionConnect);
    await app.tapText(app.l10n.connectionActionConnect);
    await release();
    expect(connector.requests, hasLength(1));
    expect(await app.savedConnections(), hasLength(1));
    expect(find.byType(TerminalScreen), findsOneWidget);
  });

  testWidgets('a snippet is saved once after two taps', (tester) async {
    final app = await TestApp.start(tester);
    app.container.read(routerProvider).push(Routes.newSnippet);
    await app.settle();
    await tester.enterText(field(app.l10n.snippetName), 'Uptime');
    await tester.enterText(field(app.l10n.snippetCommand), 'uptime');
    final release = app.holdDatabase();
    await app.tapText(app.l10n.actionSave);
    await app.tapText(app.l10n.actionSave);
    await release();
    expect(find.text(app.l10n.connectionsEmptyTitle), findsOneWidget);
  });

  testWidgets('a corrected address is used when trying again', (tester) async {
    final connector = FakeConnector([
      const ConnectionFailure(FailureKind.hostNotFound),
    ]);
    final app = await TestApp.start(
      tester,
      connections: [home],
      connector: connector,
    );
    await app.tapText('Hemservern');
    await app.tapText(app.l10n.failureEditConnection);
    await tester.enterText(field(app.l10n.formHost), 'new.example.org');
    await app.tapText(app.l10n.actionSave);
    await app.tapText(app.l10n.actionRetry);
    expect(connector.requests.last.profile.host, 'new.example.org');
  });

  testWidgets('a key whose secret stays behind is still listed', (
    tester,
  ) async {
    final store = MemorySecureStore()..refusesToDelete = true;
    final app = await TestApp.start(tester, secureStore: store);
    await app.database.into(app.database.sshKeys).insert(buildKey());
    app.container.read(routerProvider).push(Routes.keys);
    await app.settle();
    await app.tapTooltip(app.l10n.actionMore);
    await app.tapText(app.l10n.actionDelete);
    await app.tapText(app.l10n.actionDelete);
    expect(find.text(app.l10n.errorSecretNotDeleted), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);
  });

  testWidgets('the only key still has to be chosen, and can be', (
    tester,
  ) async {
    final app = await TestApp.start(tester);
    await app.database.into(app.database.sshKeys).insert(buildKey());
    app.container.read(routerProvider).push(Routes.newConnection);
    await app.settle();
    await app.tapText(app.l10n.formKey);
    await app.tapText(app.l10n.formKeyNone);
    await app.tap(find.textContaining('Laptop'));

    expect(find.byType(RadioListTile<SshKey>), findsNothing);
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text(app.l10n.formKeyNone), findsNothing);

    // Choosing the same one again closes the sheet and keeps it.
    await app.tapText('Laptop');
    await app.tap(find.textContaining('Laptop (').hitTestable());
    expect(find.byType(RadioListTile<SshKey>), findsNothing);
    expect(find.text('Laptop'), findsOneWidget);
  });

  group('importing a key from the form', () {
    Future<TestApp> openForm(
      WidgetTester tester, {
      List<SshKey> keys = const [],
    }) async {
      final app = await TestApp.start(tester);
      for (final key in keys) {
        await app.database.into(app.database.sshKeys).insert(key);
      }
      app.container.read(routerProvider).push(Routes.newConnection);
      await app.settle();
      await tester.enterText(field(app.l10n.formHost), 'new.example.org');
      await app.tapText(app.l10n.formKey);
      await app.tapText(app.l10n.formKeyNone);
      return app;
    }

    Future<void> import(TestApp app, WidgetTester tester) async {
      await tester.enterText(field(app.l10n.keysImportText), buildPrivateKey());
      await tester.enterText(field(app.l10n.keysImportName), 'Backup');
      await app.settle();
      await app.tap(find.widgetWithText(ShellTaktButton, app.l10n.keysImport));
      // The key is read in an isolate, which needs the real event loop.
      final sheet = find.text(app.l10n.keysImportBody);
      for (var i = 0; i < 100 && sheet.evaluate().isNotEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await app.settle();
      }
    }

    testWidgets('chooses the new key and keeps the rest', (tester) async {
      final app = await openForm(tester, keys: [buildKey()]);
      await app.tapText(app.l10n.keysImport);
      await import(app, tester);

      expect(find.text('Backup'), findsOneWidget);
      expect(find.text(app.l10n.formKeyNone), findsNothing);
      expect(find.text('new.example.org'), findsOneWidget);
    });

    testWidgets('starts at once when there is no key', (tester) async {
      final app = await openForm(tester);
      await import(app, tester);
      expect(find.text('Backup'), findsOneWidget);
    });

    testWidgets('keeps the choice when it is cancelled', (tester) async {
      final app = await openForm(tester, keys: [buildKey()]);
      await app.tap(find.textContaining('Laptop ('));
      await app.tapText('Laptop');
      await app.tapText(app.l10n.keysImport);
      await tester.binding.handlePopRoute();
      await app.settle();
      expect(find.text('Laptop'), findsOneWidget);
    });
  });
}
