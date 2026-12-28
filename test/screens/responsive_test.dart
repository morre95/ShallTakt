import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/app/router.dart';
import 'package:shelltakt/core/navigation/routes.dart';
import 'package:shelltakt/features/editor/presentation/editor_field.dart';

import '../support/app.dart';
import '../support/builders.dart';

/// Fails with the full layout report, which names the widget.
void expectFits(WidgetTester tester, [String? screen]) {
  final Object? error = tester.takeException();
  expect(
    error is FlutterError ? error.toStringDeep() : error,
    isNull,
    reason: screen,
  );
}

/// Fails when scrolling or another widget hides any part of [finder].
void expectVisible(WidgetTester tester, Finder finder) {
  final area = tester.getRect(finder).deflate(1);
  for (final corner in [area.topLeft, area.bottomRight]) {
    final hit = tester.hitTestOnBinding(corner);
    expect(
      hit.path.map((entry) => entry.target),
      contains(tester.renderObject(finder)),
      reason: 'covered at $corner',
    );
  }
}

/// Every screen at every size in the design. A layout that does not fit fails
/// the test by itself, because Flutter reports it as an error.
void main() {
  const layouts = {
    '360x800': (smallPhone, 1.0),
    '390x844': (mediumPhone, 1.0),
    '412x915': (largePhone, 1.0),
    'landscape': (landscapePhone, 1.0),
    'large text': (smallPhone, 2.0),
    'large text in landscape': (landscapePhone, 1.5),
  };
  final connections = [
    buildProfile(),
    buildProfile(
      id: 'long',
      name: 'En server med ett ovanligt långt namn som inte får plats',
      host: 'a-very-long-host-name.internal.department.example.org',
    ),
  ];

  for (final MapEntry(key: name, value: (size, textScale)) in layouts.entries) {
    group(name, () {
      Future<TestApp> start(WidgetTester tester) => TestApp.start(
        tester,
        size: size,
        textScale: textScale,
        connections: connections,
      );

      testWidgets('management screens fit', (tester) async {
        final app = await start(tester);
        for (final route in [
          Routes.sessions,
          Routes.snippets,
          Routes.settings,
          Routes.newConnection,
          Routes.connection('long'),
          Routes.newSnippet,
          Routes.appearance,
          Routes.terminalSettings,
          Routes.keyboard,
          Routes.customizeKeys,
          Routes.connectionSettings,
          Routes.security,
          Routes.keys,
          Routes.trustedHosts,
          Routes.about,
        ]) {
          app.container.read(routerProvider).go(route);
          await app.settle();
          expectFits(tester, route);
        }
      });

      testWidgets('the terminal fits with and without keyboard', (
        tester,
      ) async {
        final app = await start(tester);
        await app.tapText(connections.last.name);
        expectFits(tester);
        await app.showKeyboard(height: size == landscapePhone ? 264 : 300);
        app.session.editor.replaceAll(List.filled(8, 'echo rad').join('\n'));
        await app.settle();
        expectFits(tester);
        expectVisible(tester, find.byType(EditorField));
        app.session.editor.toggleSize();
        await app.settle();
        expectFits(tester);
        expectVisible(tester, find.byType(EditorField));

        for (final route in [
          Routes.terminalEditor(app.session.id),
          Routes.terminalHistory(app.session.id),
        ]) {
          app.container.read(routerProvider).push(route);
          await app.settle();
          expectFits(tester, route);
        }
      });

      testWidgets('what Tab found is in view above the keyboard', (
        tester,
      ) async {
        final app = await start(tester);
        await app.tapText(connections.last.name);
        await app.showKeyboard(height: 200);

        Future<void> expectAnswers(String draft) async {
          for (final (word, answer) in [
            ('ls ~/webb/', 'css/'),
            ('ls webb', app.l10n.editorFolderUnknown),
          ]) {
            app.session.editor.replaceAll('$draft$word');
            await app.session.completer.complete(() async => const []);
            await app.settle();
            expectFits(tester, '$draft$word');
            expectVisible(tester, find.text(answer).last);
          }
        }

        await expectAnswers('');
        await expectAnswers('echo a\n' * 8);
        app.container
            .read(routerProvider)
            .push(Routes.terminalEditor(app.session.id));
        await app.settle();
        await expectAnswers('echo a\n' * 8);
      });
    });
  }

  testWidgets('touch targets and labels meet the guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await TestApp.start(tester, connections: connections);
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await check();
    for (final route in [Routes.settings, Routes.security, Routes.keyboard]) {
      app.container.read(routerProvider).go(route);
      await app.settle();
      await check();
    }
    semantics.dispose();
  });
}
