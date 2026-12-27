import 'package:flutter/foundation.dart';

import '../domain/toolbar_key.dart';

enum LatchState {
  off,

  /// Applies to the next key only.
  once,

  /// Applies until released.
  locked,
}

/// State of the Ctrl and Alt keys for one session.
class KeyboardController extends ChangeNotifier {
  final Map<KeyModifier, LatchState> _latches = {
    for (final modifier in KeyModifier.values) modifier: LatchState.off,
  };

  LatchState stateOf(KeyModifier modifier) => _latches[modifier]!;
  bool isActive(KeyModifier modifier) => stateOf(modifier) != LatchState.off;
  bool get hasActiveModifier => KeyModifier.values.any(isActive);

  /// Tap: arms the modifier for one key, or releases it.
  void toggle(KeyModifier modifier) =>
      _set(modifier, isActive(modifier) ? LatchState.off : LatchState.once);

  /// Long press: keeps the modifier until it is tapped.
  void lock(KeyModifier modifier) => _set(modifier, LatchState.locked);

  /// Returns the active modifiers for a key press and releases the ones that
  /// were armed for a single key.
  ({bool ctrl, bool alt}) consume() {
    final active = (
      ctrl: isActive(KeyModifier.ctrl),
      alt: isActive(KeyModifier.alt),
    );
    var hasChanged = false;
    for (final modifier in KeyModifier.values) {
      if (_latches[modifier] == LatchState.once) {
        _latches[modifier] = LatchState.off;
        hasChanged = true;
      }
    }
    if (hasChanged) notifyListeners();
    return active;
  }

  void _set(KeyModifier modifier, LatchState state) {
    if (_latches[modifier] == state) return;
    _latches[modifier] = state;
    notifyListeners();
  }
}
