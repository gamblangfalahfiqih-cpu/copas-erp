Future<bool> downloadTextFile({
  required String filename,
  required String content,
  required String mimeType,
}) async {
  // Fallback untuk platform selain web (Android / iOS / Desktop)
  return false;
}