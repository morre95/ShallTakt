// Temporary: renders screens to files for a visual check.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/app/router.dart';
import 'package:shelltakt/core/navigation/routes.dart';

import 'package:shelltakt/features/keyboard/presentation/terminal_key.dart';
import 'package:shelltakt/features/sessions/application/session_manager.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';

import 'support/app.dart';
import 'support/builders.dart';
import 'support/fakes.dart';

const out = '/tmp/claude-1000/s/192054955625/scratchpad/shots';

Future<void> shot(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  await tester.runAsync(() async {
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & view.size);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$out/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  final connections = [
    buildProfile().copyWith(isFavorite: true),
    buildProfile(
      id: 'work',
      name: 'Jobbet',
      host: '10.0.0.4',
      username: 'deploy',
    ).copyWith(colorIndex: 2),
    buildProfile(
      id: 'pi',
      name: 'Raspberry Pi i garaget',
      host: 'pi.local',
      port: 2222,
    ).copyWith(colorIndex: 1),
  ];

  testWidgets('welcome and demo', (tester) async {
    final app = await TestApp.start(tester);
    await shot(tester, '01_welcome');
    await app.openDemo();
    await shot(tester, '02_demo');
    app.session.editor.replaceAll('ls -lah');
    await app.settle();
    await app.tapText(app.l10n.editorRun);
    app.session.editor.replaceAll('cd /srv/webb\ngit pull\nls -lah');
    await app.settle();
    await app.showKeyboard();
    await shot(tester, '03_demo_keyboard');
    app.container
        .read(routerProvider)
        .push(Routes.terminalEditor(app.session.id));
    await app.settle();
    await shot(tester, '04_fullscreen');
  });

  testWidgets('connections', (tester) async {
    final app = await TestApp.start(tester, connections: connections);
    await shot(tester, '05_connections');
    final router = app.container.read(routerProvider);
    for (final (name, route) in [
      ('06_new', Routes.newConnection),
      ('07_appearance', Routes.appearance),
      ('08_terminal', Routes.terminalSettings),
      ('09_keyboard', Routes.keyboard),
      ('10_customize', Routes.customizeKeys),
      ('11_connsettings', Routes.connectionSettings),
      ('12_security', Routes.security),
      ('13_keys', Routes.keys),
      ('14_hosts', Routes.trustedHosts),
      ('15_about', Routes.about),
      ('16_snippet', Routes.newSnippet),
    ]) {
      router.push(route);
      await app.settle();
      await shot(tester, name);
      router.pop();
      await app.settle();
    }
    router.go(Routes.settings);
    await app.settle();
    await shot(tester, '17_settings');
    router.go(Routes.snippets);
    await app.settle();
    await shot(tester, '18_snippets');
  });

  Future<TestApp> openShell(
    WidgetTester tester, {
    Size size = mediumPhone,
    double textScale = 1,
  }) async {
    final connector = FakeConnector();
    final app = await TestApp.start(
      tester,
      size: size,
      textScale: textScale,
      connector: connector,
      connections: connections,
    );
    await app.tapText('Hemservern');
    connector.last.emit(
      'Linux hemservern 6.12 x86_64\r\n\r\n'
      '\x1b[32merik@hemservern\x1b[0m:\x1b[34m~\x1b[0m\$ systemctl status nginx\r\n'
      '\x1b[32m●\x1b[0m nginx.service - A high performance web server\r\n'
      '     Active: \x1b[32mactive (running)\x1b[0m since Mon 09:12\r\n'
      '\x1b[32merik@hemservern\x1b[0m:\x1b[34m~\x1b[0m\$ ',
    );
    await app.settle();
    return app;
  }

  for (final (name, size, scale) in [
    ('land', landscapePhone, 1.0),
    ('large', smallPhone, 2.0),
    ('small', smallPhone, 1.0),
  ]) {
    testWidgets('terminal $name', (tester) async {
      final app = await openShell(tester, size: size, textScale: scale);
      await shot(tester, '20_${name}_terminal');
      await app.showKeyboard(height: size == landscapePhone ? 200 : 300);
      app.session.editor.replaceAll('sudo apt update\nsudo apt upgrade -y');
      await app.settle();
      await shot(tester, '21_${name}_keyboard');
      app.container
          .read(routerProvider)
          .push(Routes.terminalEditor(app.session.id));
      await app.settle();
      await shot(tester, '22_${name}_editor');
    });
  }

  testWidgets('sessions', (tester) async {
    final app = await openShell(tester);
    app.session.editor.replaceAll('uptime');
    await app.settle();
    await app.tapText(app.l10n.editorRun);
    await app.tap(find.byIcon(Icons.layers_rounded));
    await shot(tester, '30_switcher');
    app.sendBack();
    await app.settle();
    await app.tap(find.byIcon(Icons.more_vert_rounded));
    await shot(tester, '31_menu');
    app.sendBack();
    await app.settle();
    final router = app.container.read(routerProvider);
    router.push(Routes.terminalHistory(app.session.id));
    await app.settle();
    await shot(tester, '32_history');
    router.pop();
    await app.settle();
    await app.tap(find.byIcon(Icons.bolt_rounded));
    await app.showKeyboard();
    await app.tap(find.widgetWithText(TerminalKey, 'Ctrl'));
    await shot(tester, '33_direct_ctrl');
    router.go(Routes.sessions);
    tester.view.viewInsets = FakeViewPadding.zero;
    await app.settle();
    await shot(tester, '34_sessions');
  });

  testWidgets('dialogs', (tester) async {
    final app = await TestApp.start(tester, connections: connections);
    final interactor = app.container.read(connectionInteractorProvider);
    interactor.confirmHostKey(
      UnknownHostKey(
        buildHostKey(
          fingerprint: 'SHA256:p2QAMXNIC1TJYWeIOttrVc98/R1BUFWu3/LiyKgUfQM',
        ),
      ),
    );
    await app.settle();
    await shot(tester, '40_hostkey');
    app.sendBack();
    await app.settle();
    interactor.confirmHostKey(
      ChangedHostKey(
        buildHostKey(
          fingerprint: 'SHA256:p2QAMXNIC1TJYWeIOttrVc98/R1BUFWu3/LiyKgUfQM',
        ),
        previous: buildHostKey(
          fingerprint: 'SHA256:uNiVztksCsDhcc0u9e8BrTM7ZLmXnkKVuQd3ftZhd8c',
        ),
      ),
    );
    await app.settle();
    await shot(tester, '41_changed');
    app.sendBack();
    await app.settle();
    interactor.requestPassword(connections.first, isRetry: true);
    await app.settle();
    await shot(tester, '42_password');
  });
}
