import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/connections/domain/address_parser.dart';

void main() {
  group('isValidHost', () {
    for (final host in [
      'example.org',
      'my-server',
      'server.local.',
      '192.168.1.10',
      '::1',
      'fe80::1%wlan0',
      '2001:db8::42',
    ]) {
      test('accepts $host', () => expect(isValidHost(host), isTrue));
    }
    for (final host in [
      '',
      '256.1.1.1',
      '1.2.3',
      'has space',
      '-start.example.org',
      'a..b',
      'host:22',
      'https://example.org',
    ]) {
      test('rejects "$host"', () => expect(isValidHost(host), isFalse));
    }
  });

  group('parseAddress', () {
    test('reads user and host', () {
      expect(parseAddress('alex@example.org'), (
        username: 'alex',
        host: 'example.org',
        port: null,
      ));
    });

    test('reads a port', () {
      expect(parseAddress('alex@example.org:2222')?.port, 2222);
    });

    test('reads IPv6 with and without brackets', () {
      expect(parseAddress('alex@[::1]:2222'), (
        username: 'alex',
        host: '::1',
        port: 2222,
      ));
      expect(parseAddress('alex@2001:db8::1')?.host, '2001:db8::1');
    });

    test('accepts a copied ssh command or link', () {
      expect(parseAddress('ssh alex@example.org')?.host, 'example.org');
      expect(parseAddress('ssh://alex@example.org')?.host, 'example.org');
    });

    for (final address in [
      'example.org',
      '@example.org',
      'alex@',
      'alex@example.org:0',
      'alex@example.org:70000',
      'al ex@example.org',
    ]) {
      test('rejects "$address"', () => expect(parseAddress(address), isNull));
    }
  });

  test('parsePort only accepts the valid range', () {
    expect(parsePort('22'), 22);
    expect(parsePort('0'), isNull);
    expect(parsePort('65536'), isNull);
    expect(parsePort('abc'), isNull);
  });

  test('cleanHost removes brackets and spaces', () {
    expect(cleanHost(' [::1] '), '::1');
  });
}
