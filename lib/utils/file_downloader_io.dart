import 'dart:convert';
import 'dart:io';

Directory? _resolveDownloadDirectory() {
  final candidates = <String>[];

  if (Platform.isWindows) {
    final userProfile = Platform.environment['USERPROFILE'];
    final oneDrive = Platform.environment['OneDrive'];
    if (userProfile != null && userProfile.isNotEmpty) {
      candidates.add('$userProfile${Platform.pathSeparator}Downloads');
      candidates.add('$userProfile${Platform.pathSeparator}Documents');
      candidates.add(userProfile);
    }
    if (oneDrive != null && oneDrive.isNotEmpty) {
      candidates.add('$oneDrive${Platform.pathSeparator}Downloads');
    }
  } else if (Platform.isMacOS || Platform.isLinux) {
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      candidates.add('$home${Platform.pathSeparator}Downloads');
      candidates.add('$home${Platform.pathSeparator}Documents');
      candidates.add(home);
    }
  } else if (Platform.isAndroid) {
    candidates.add('/storage/emulated/0/Download');
  }

  for (final path in candidates) {
    final dir = Directory(path);
    if (dir.existsSync()) return dir;
  }
  return null;
}

String _withSuffix(String filename, int index) {
  final dot = filename.lastIndexOf('.');
  if (dot <= 0) return '$filename ($index)';
  final name = filename.substring(0, dot);
  final ext = filename.substring(dot);
  return '$name ($index)$ext';
}

Future<bool> downloadTextFile({
  required String filename,
  required String content,
  required String mimeType,
}) async {
  final dir = _resolveDownloadDirectory();
  if (dir == null) return false;

  final bytes = utf8.encode(content);
  final safeName = filename.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');

  for (int i = 0; i <= 20; i++) {
    final targetName = i == 0 ? safeName : _withSuffix(safeName, i);
    final file = File('${dir.path}${Platform.pathSeparator}$targetName');
    try {
      await file.writeAsBytes(bytes, flush: true);
      if (Platform.isWindows) {
        try {
          await Process.start('explorer.exe', [dir.path]);
        } catch (_) {}
      }
      return true;
    } on FileSystemException {
      // Jika file sedang dibuka di Excel (terkunci), coba nama dengan akhiran (1), (2), dst.
      continue;
    }
  }
  return false;
}