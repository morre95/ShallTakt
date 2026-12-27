import 'dart:io';

/// Result of parsing `user@host:port`.
typedef ParsedAddress = ({String username, String host, int? port});

final _label = RegExp(r'^[a-z0-9_]([a-z0-9_-]{0,61}[a-z0-9_])?$');
final _onlyDigitsAndDots = RegExp(r'^[0-9.]+$');

/// Whether [value] is a DNS name, an IPv4 or an IPv6 address.
bool isValidHost(String value) {
  final host = value.trim();
  if (host.isEmpty || host.length > 253) return false;
  // A zone such as `%wlan0` is allowed on link-local addresses.
  if (InternetAddress.tryParse(host.split('%').first) != null) return true;
  if (host.contains(':') || _onlyDigitsAndDots.hasMatch(host)) return false;
  final name = host.endsWith('.') ? host.substring(0, host.length - 1) : host;
  return name.toLowerCase().split('.').every(_label.hasMatch);
}

bool isValidUsername(String value) =>
    value.isNotEmpty && !value.contains(RegExp(r'[\s\x00-\x1f]'));

/// Port in range, or null.
int? parsePort(String value) {
  final port = int.tryParse(value.trim());
  return port != null && port >= 1 && port <= 65535 ? port : null;
}

/// Removes the brackets people copy along with an IPv6 address.
String cleanHost(String value) {
  final host = value.trim();
  return host.startsWith('[') && host.endsWith(']')
      ? host.substring(1, host.length - 1)
      : host;
}

/// Reads `user@host`, `user@host:port` and `user@[ipv6]:port`. Accepts a
/// leading `ssh ` or `ssh://`, because that is what people have at hand.
ParsedAddress? parseAddress(String input) {
  final text = input.trim().replaceFirst(RegExp(r'^ssh(://|\s+)'), '');
  final at = text.lastIndexOf('@');
  if (at <= 0) return null;
  final username = text.substring(0, at);
  final target = text.substring(at + 1);

  final bracketed = RegExp(r'^\[([^\]]+)\](?::(\d+))?$').firstMatch(target);
  final plain = RegExp(r'^([^:]+)(?::(\d+))?$').firstMatch(target);
  // More than one colon without brackets can only be a bare IPv6 address.
  final match = bracketed ?? plain;
  final host = match?.group(1) ?? target;
  final portText = match?.group(2);
  final port = portText == null ? null : parsePort(portText);

  if (!isValidUsername(username) || !isValidHost(host)) return null;
  if (portText != null && port == null) return null;
  return (username: username, host: host, port: port);
}
