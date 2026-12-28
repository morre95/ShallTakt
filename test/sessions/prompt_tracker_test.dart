import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/sessions/domain/prompt_tracker.dart';

void main() {
  late PromptTracker tracker;

  setUp(() => tracker = PromptTracker());

  test('claims nothing before the first command', () {
    expect(tracker.isReady(''), isTrue);
    expect(tracker.isReady('Compiling'), isTrue);
  });

  test('expects the ending the prompt had', () {
    tracker.onRun(r'alex@home:~$ ');
    expect(tracker.isReady(''), isFalse);
    expect(tracker.isReady('Continue? [Y/n] '), isFalse);
    expect(tracker.isReady(r'alex@home:~$ '), isTrue);
  });

  test('accepts another directory in the prompt', () {
    tracker.onRun(r'alex@home:~$ ');
    expect(tracker.isReady(r'alex@home:/tmp$ '), isTrue);
  });

  test('works with prompts that are not letters or have no space', () {
    tracker.onRun('~ ❯ ');
    expect(tracker.isReady('/srv ❯ '), isTrue);
    tracker.onRun('C:>');
    expect(tracker.isReady('D:>'), isTrue);
  });

  test('learns the prompt of a program once something is run in it', () {
    tracker.onRun(r'alex@home:~$ ');
    expect(tracker.isReady('>>> '), isFalse);
    tracker.onRun('>>> ');
    expect(tracker.isReady('>>> '), isTrue);
  });

  test('knows the shell again after a question or a program', () {
    tracker
      ..onRun(r'alex@home:~$ ')
      ..onRun('Continue? [Y/n] ');
    expect(tracker.isReady(r'alex@home:~$ '), isTrue);
    tracker.onRun('>>> ');
    expect(tracker.isReady(r'alex@home:~$ '), isTrue);
    expect(tracker.isReady('Unpacking...'), isFalse);
  });

  test('keeps the prompt when a command is typed ahead', () {
    tracker
      ..onRun(r'alex@home:~$ ')
      ..onRun('');
    expect(tracker.isReady(r'alex@home:~$ '), isTrue);
    expect(tracker.isReady(''), isFalse);
  });
}
