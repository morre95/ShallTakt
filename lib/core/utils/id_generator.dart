import 'dart:math';

final _random = Random.secure();

/// Random 128-bit identifier in hex.
String generateId() => [
  for (var i = 0; i < 16; i++)
    _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();
