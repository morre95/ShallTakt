import '../../ssh/domain/remote_files.dart';

/// Control characters, and marks that turn the direction of text around. With
/// them a server can make a name look like another one.
final _deceptive = RegExp(
  r'[\u0000-\u001f\u007f-\u009f\u200e\u200f\u202a-\u202e\u2066-\u2069]',
);

/// [name] as it can be shown. Never use it in a path.
String visibleName(String name) => name.replaceAll(_deceptive, '\ufffd');

/// Whether the user can give a file this name.
bool isValidFileName(String name) =>
    name.isNotEmpty &&
    name != '.' &&
    name != '..' &&
    !name.contains('/') &&
    !name.contains(_deceptive);

/// [name] from somewhere else, made fit for a new file.
String safeFileName(String name) {
  final safe = name.replaceAll(_deceptive, '_').replaceAll('/', '_');
  return isValidFileName(safe) ? safe : 'file';
}

/// Folders first, and then in the order of the alphabet.
int compareFiles(RemoteFile a, RemoteFile b) {
  if (a.isFolder != b.isFolder) return a.isFolder ? -1 : 1;
  final order = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return order != 0 ? order : a.name.compareTo(b.name);
}

/// "rw-r--r--"
String formatPermissions(int permissions) => [
  for (var bit = 8; bit >= 0; bit--)
    permissions >> bit & 1 == 1 ? 'xwr'[bit % 3] : '-',
].join();
