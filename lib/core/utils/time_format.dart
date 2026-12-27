import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';

/// "today 20:58", "yesterday 21:14", or a date for anything older.
String formatRelativeDay(
  AppLocalizations l10n,
  DateTime time, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(time.year, time.month, time.day)).inDays;
  final clock = DateFormat.Hm(l10n.localeName).format(time);
  return switch (days) {
    0 => l10n.timeToday(clock),
    1 => l10n.timeYesterday(clock),
    _ => formatDate(l10n, time, now: today),
  };
}

/// "24 December", with the year when it is not the current one.
String formatDate(AppLocalizations l10n, DateTime time, {DateTime? now}) {
  final isThisYear = time.year == (now ?? DateTime.now()).year;
  final format = isThisYear
      ? DateFormat.MMMMd(l10n.localeName)
      : DateFormat.yMMMMd(l10n.localeName);
  return format.format(time);
}
