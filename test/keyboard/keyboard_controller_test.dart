import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/keyboard/application/keyboard_controller.dart';
import 'package:shelltakt/features/keyboard/domain/toolbar_key.dart';

void main() {
  late KeyboardController keyboard;

  setUp(() => keyboard = KeyboardController());
  tearDown(() => keyboard.dispose());

  test('a tapped modifier applies to one key', () {
    keyboard.toggle(KeyModifier.ctrl);
    expect(keyboard.consume(), (ctrl: true, alt: false));
    expect(keyboard.consume(), (ctrl: false, alt: false));
  });

  test('a locked modifier stays until it is tapped', () {
    keyboard.lock(KeyModifier.alt);
    keyboard.consume();
    expect(keyboard.consume(), (ctrl: false, alt: true));
    keyboard.toggle(KeyModifier.alt);
    expect(keyboard.hasActiveModifier, isFalse);
  });

  test('a second tap releases the modifier', () {
    keyboard
      ..toggle(KeyModifier.ctrl)
      ..toggle(KeyModifier.ctrl);
    expect(keyboard.stateOf(KeyModifier.ctrl), LatchState.off);
  });

  test('modifiers can be combined', () {
    keyboard
      ..toggle(KeyModifier.ctrl)
      ..toggle(KeyModifier.alt);
    expect(keyboard.consume(), (ctrl: true, alt: true));
  });
}
