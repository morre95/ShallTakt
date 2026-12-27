import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main` with a loaded instance, so settings can be read
/// synchronously before the first frame.
final preferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw StateError('preferencesProvider was not overridden'),
);
