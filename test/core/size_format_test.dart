import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/utils/size_format.dart';
import 'package:shelltakt/l10n/generated/app_localizations_en.dart';
import 'package:shelltakt/l10n/generated/app_localizations_sv.dart';

void main() {
  test('sizes are short and have one decimal when it matters', () {
    final l10n = AppLocalizationsEn();
    String format(int bytes) => formatSize(l10n, bytes);
    expect(format(0), '0 bytes');
    expect(format(1), '1 byte');
    expect(format(999), '999 bytes');
    expect(format(1000), '1 kB');
    expect(format(2130), '2.1 kB');
    expect(format(9960), '10 kB');
    expect(format(999600), '1 MB');
    expect(format(41200000), '41 MB');
    expect(format(5000000000000000), '5000 TB');
  });

  test('sizes follow the language', () {
    expect(formatSize(AppLocalizationsSv(), 2130), '2,1 kB');
  });
}
