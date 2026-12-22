import 'dart:io';

File? _resolveStorageFile(String key) {
  String? baseDir;

  if (Platform.isWindows) {
    baseDir = Platform.environment['LOCALAPPDATA'] ??
        Platform.environment['APPDATA'];
    if (baseDir == null || baseDir.isEmpty) {
      final userProfile = Platform.environment['USERPROFILE'];
      if (userProfile != null && userProfile.isNotEmpty) {
        final docs = Directory('$userProfile${Platform.pathSeparator}Documents');
        baseDir = docs.existsSync() ? docs.path : userProfile;
      }
    }
  } else if (Platform.isMacOS) {
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final appSupport = Directory('$home/Library/Application Support');
      baseDir = appSupport.existsSync() ? appSupport.path : home;
    }
  } else if (Platform.isLinux) {
    final xdg = Platform.environment['XDG_DATA_HOME'];
    final home = Platform.environment['HOME'];
    if (xdg != null && xdg.isNotEmpty) {
      baseDir = xdg;
    } else if (home != null && home.isNotEmpty) {
      baseDir = '$home/.local/share';
    }
  } else {
    // Android / iOS: gunakan package shared_preferences jika nanti di-build ke mobile
    return null;
  }

  if (baseDir == null || baseDir.isEmpty) return null;

  final safeKey = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  final appDir = Directory('$baseDir${Platform.pathSeparator}CopasERP');
  return File('${appDir.path}${Platform.pathSeparator}$safeKey.json');
}

Future<String?> readStorage(String key) async {
  try {
    final file = _resolveStorageFile(key);
    if (file == null || !await file.exists()) return null;
    return await file.readAsString();
  } catch (_) {
    return null;
  }
}

Future<bool> writeStorage(String key, String value) async {
  try {
    final file = _resolveStorageFile(key);
    if (file == null) return false;
    await file.parent.create(recursive: true);
    await file.writeAsString(value, flush: true);
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> removeStorage(String key) async {
  try {
    final file = _resolveStorageFile(key);
    if (file == null) return false;
    if (await file.exists()) {
      await file.delete();
    }
    return true;
  } catch (_) {
    return false;
  }
}