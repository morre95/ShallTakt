import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';

/// "412 bytes", "2.1 kB" or "41 MB". One kilobyte is 1000 bytes.
String formatSize(AppLocalizations l10n, int bytes) {
  if (bytes < 1000) return l10n.sizeBytes(bytes);
  const units = ['kB', 'MB', 'GB', 'TB'];
  var value = bytes / 1000;
  var unit = 0;
  while (value >= 999.5 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  final digits = NumberFormat(value < 9.95 ? '0.#' : '0', l10n.localeName);
  return '${digits.format(value)} ${units[unit]}';
}
