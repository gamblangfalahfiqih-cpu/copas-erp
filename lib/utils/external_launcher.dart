import 'external_launcher_stub.dart'
    if (dart.library.html) 'external_launcher_web.dart'
    if (dart.library.io) 'external_launcher_io.dart' as impl;

Future<bool> openExternalUrl(String url) => impl.openExternalUrl(url);

/// Normalisasi nomor HP ke format internasional WhatsApp (contoh: 0812... -> 62812...).
String normalizeWaPhone(String rawPhone) {
  final digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  if (digits.startsWith('0')) {
    return '62${digits.substring(1)}';
  }
  if (digits.startsWith('8')) {
    return '62$digits';
  }
  return digits;
}

String buildWhatsAppUrl({
  required String phone,
  required String message,
}) {
  final normalizedPhone = normalizeWaPhone(phone);
  if (normalizedPhone.isEmpty) return '';
  final encodedText = Uri.encodeComponent(message);
  return 'https://wa.me/$normalizedPhone?text=$encodedText';
}

Future<bool> openWhatsAppChat({
  required String phone,
  required String message,
}) {
  final url = buildWhatsAppUrl(phone: phone, message: message);
  if (url.isEmpty) return Future.value(false);
  return openExternalUrl(url);
}