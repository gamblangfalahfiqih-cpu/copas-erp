// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

Future<String?> readStorage(String key) async {
  try {
    return html.window.localStorage[key];
  } catch (_) {
    return null;
  }
}

Future<bool> writeStorage(String key, String value) async {
  try {
    html.window.localStorage[key] = value;
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> removeStorage(String key) async {
  try {
    html.window.localStorage.remove(key);
    return true;
  } catch (_) {
    return false;
  }
}