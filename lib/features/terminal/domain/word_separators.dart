/// Characters that end a word when the user selects one. Paths, addresses,
/// options and URLs stay whole, because those are what people copy.
final terminalWordSeparators = {
  0,
  ...' \t"\'`|;<>()[]{}&'.codeUnits,
  // Box drawing used by tables and full-screen programs.
  for (var code = 0x2500; code <= 0x257F; code++) code,
};
