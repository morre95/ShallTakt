import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';
import 'package:shelltakt/features/sessions/application/session_manager.dart';

import '../support/app.dart';
import '../support/builders.dart';

void main() {
  /// Asks through the same object as a real connection does.
  Future<(TestApp, List<bool>)> ask(
    WidgetTester tester,
    HostKeyCheck check,
  ) async {
    final app = await TestApp.start(tester);
    final answers = <bool>[];
    app.container
        .read(connectionInteractorProvider)
        .confirmHostKey(check)
        .then(answers.add);
    await app.settle();
    return (app, answers);
  }

  final unknown = UnknownHostKey(buildHostKey());
  final changed = ChangedHostKey(
    buildHostKey(fingerprint: 'SHA256:second'),
    previous: buildHostKey(),
  );

  testWidgets('shows what the user has to compare', (tester) async {
    final (app, _) = await ask(tester, unknown);
    expect(find.text(app.l10n.hostKeyTitle), findsOneWidget);
    expect(find.textContaining('home.example.org'), findsOneWidget);
    expect(find.textContaining('22'), findsOneWidget);
    expect(find.textContaining('ED25519'), findsOneWidget);
    expect(find.textContaining('SHA256:first'), findsOneWidget);
  });

  testWidgets('trusts only when the button is pressed', (tester) async {
    final (app, answers) = await ask(tester, unknown);
    await app.tapText(app.l10n.hostKeyTrust);
    expect(answers, [true]);
  });

  testWidgets('a tap outside or back does not mean yes', (tester) async {
    final (app, answers) = await ask(tester, unknown);
    await tester.tapAt(const Offset(5, 5));
    await app.settle();
    expect(answers, isNot(contains(true)));
    app.sendBack();
    await app.settle();
    expect(answers, [false]);
  });

  testWidgets('a changed key takes two deliberate steps', (tester) async {
    final (app, answers) = await ask(tester, changed);
    expect(find.text(app.l10n.hostKeyChangedTitle), findsOneWidget);
    expect(find.textContaining('SHA256:first'), findsOneWidget);
    expect(find.textContaining('SHA256:second'), findsOneWidget);

    await app.tapText(app.l10n.hostKeyReplace);
    await app.tapText(app.l10n.hostKeyReplaceConfirm);
    expect(answers, isEmpty, reason: 'the box is not ticked yet');

    await app.tapText(app.l10n.hostKeyReplaceCheck);
    await app.tapText(app.l10n.hostKeyReplaceConfirm);
    expect(answers, [true]);
  });
}
