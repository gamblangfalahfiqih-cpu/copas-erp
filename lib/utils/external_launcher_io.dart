import 'dart:io';
import 'package:flutter/foundation.dart';

Future<bool> openExternalUrl(String url) async {
  try {
    if (Platform.isWindows) {
      await Process.start(
        'rundll32',
        ['url.dll,FileProtocolHandler', url],
      );
      return true;
    } else if (Platform.isMacOS) {
      await Process.start('open', [url]);
      return true;
    } else if (Platform.isLinux) {
      await Process.start('xdg-open', [url]);
      return true;
    }
    return false;
  } catch (e) {
    debugPrint('[Launcher] Gagal membuka URL: $e');
    return false;
  }
}