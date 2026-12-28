import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/design_system/components/dialogs.dart';
import 'package:shelltakt/features/sessions/application/session_manager.dart';
import 'package:shelltakt/features/ssh/domain/connection_interactor.dart';

import '../support/app.dart';
import '../support/builders.dart';

void main() {
  /// Asks through the same object as a real connection does. The list gets the
  /// answer, or null when the user backs out.
  Future<(TestApp, List<T?>)> ask<T>(
    WidgetTester tester,
    Future<T?> Function(ConnectionInteractor interactor) question, {
    Size size = mediumPhone,
  }) async {
    final app = await TestApp.start(tester, size: size);
    final answers = <T?>[];
    question(
      app.container.read(connectionInteractorProvider),
    ).then(answers.add);
    await app.settle();
    return (app, answers);
  }

  Finder fields() => find.byType(EditableText);
  bool isObscured(WidgetTester tester, Finder field) =>
      tester.widget<EditableText>(field).obscureText;

  testWidgets('the field stays in view above the keyboard in landscape', (
    tester,
  ) async {
    final (app, _) = await ask(
      tester,
      (i) => i.requestPassword(buildProfile(), isRetry: false),
      size: landscapePhone,
    );
    const keyboard = 264.0;
    await app.showKeyboard(height: keyboard);
    final dialog = tester.getRect(
      find.descendant(
        of: find.byType(ShellTaktDialog),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    final field = tester.getRect(fields().last);
    expect(dialog.bottom, lessThanOrEqualTo(landscapePhone.height - keyboard));
    expect(field.top, greaterThanOrEqualTo(dialog.top));
    expect(field.bottom, lessThanOrEqualTo(dialog.bottom));
  });

  group('the password', () {
    Future<(TestApp, List<SecretAnswer?>)> askPassword(
      WidgetTester tester, {
      bool isRetry = false,
    }) =>
        ask(tester, (i) => i.requestPassword(buildProfile(), isRetry: isRetry));

    testWidgets('is hidden and not saved unless asked', (tester) async {
      final (app, answers) = await askPassword(tester);
      expect(isObscured(tester, fields().last), isTrue);
      await tester.enterText(fields().last, 'made up');
      await app.settle();
      await app.tapText(app.l10n.connectionActionConnect);
      expect(answers.single?.value, 'made up');
      expect(answers.single?.remember, isFalse);
    });

    testWidgets('is saved when the box is ticked', (tester) async {
      final (app, answers) = await askPassword(tester);
      await tester.enterText(fields().last, 'made up');
      await app.tapText(app.l10n.authRemember);
      await app.tapText(app.l10n.connectionActionConnect);
      expect(answers.single?.remember, isTrue);
    });

    testWidgets('says that the last one was wrong', (tester) async {
      final (app, _) = await askPassword(tester, isRetry: true);
      expect(find.text(app.l10n.authRetry), findsOneWidget);
    });

    testWidgets('cannot be empty', (tester) async {
      final (app, answers) = await askPassword(tester);
      await app.tapText(app.l10n.connectionActionConnect);
      expect(answers, isEmpty);
    });

    testWidgets('is not given when the user backs out', (tester) async {
      final (app, answers) = await askPassword(tester);
      await tester.enterText(fields().last, 'made up');
      await app.tapText(app.l10n.actionCancel);
      expect(answers, [null]);
    });
  });

  testWidgets('asks for the passphrase of the key it is for', (tester) async {
    final (app, answers) = await ask(
      tester,
      (i) => i.requestPassphrase(buildKey(name: 'laptop'), isRetry: true),
    );
    expect(find.text(app.l10n.passphraseTitle('laptop')), findsOneWidget);
    expect(find.text(app.l10n.passphraseRetry), findsOneWidget);
    await tester.enterText(fields().last, 'made up');
    await app.settle();
    await app.tapText(app.l10n.passphraseUnlock);
    expect(answers.single?.value, 'made up');
  });

  group('questions from the server', () {
    Future<(TestApp, List<List<String>?>)> challenge(WidgetTester tester) =>
        ask(
          tester,
          (i) => i.answerChallenge(
            buildProfile(),
            const AuthChallenge(
              title: '',
              instruction: 'Open your\x1b[2J app',
              prompts: [
                ChallengePrompt('Account: ', echo: true),
                ChallengePrompt('Verification code: ', echo: false),
              ],
            ),
          ),
        );

    testWidgets('are answered in order and hide secrets', (tester) async {
      final (app, answers) = await challenge(tester);
      final account = fields().at(fields().evaluate().length - 2);
      expect(isObscured(tester, account), isFalse);
      expect(isObscured(tester, fields().last), isTrue);
      await tester.enterText(account, 'alex');
      await tester.enterText(fields().last, '123456');
      await app.tapText(app.l10n.connectionActionConnect);
      expect(answers.single, ['alex', '123456']);
    });

    testWidgets('cannot smuggle in control characters', (tester) async {
      await challenge(tester);
      expect(find.textContaining('\x1b'), findsNothing);
      expect(find.textContaining('Open your'), findsOneWidget);
    });

    testWidgets('end the attempt when the user backs out', (tester) async {
      final (app, answers) = await challenge(tester);
      await app.tapText(app.l10n.actionCancel);
      expect(answers, [null]);
    });
  });
}
