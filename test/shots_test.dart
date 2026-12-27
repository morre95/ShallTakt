// Temporary: renders screens to files for a visual check.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shelltakt/app/router.dart';
import 'package:shelltakt/core/navigation/routes.dart';

import 'support/app.dart';
import 'support/builders.dart';

const out = '/tmp/claude-1000/s/192054955625/scratchpad/shots';

Future<void> loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in entry['fonts'] as List) {
      loader.addFont(rootBundle.load((font as Map)['asset'] as String));
    }
    await loader.load();
  }
}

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
  setUpAll(loadFonts);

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
}
