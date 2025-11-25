import 'dart:typed_data';

Future<Uint8List?> readFileIOImpl(String filePath) async {
  // On web, we don't have file system access, so return null
  // Files should be stored as base64 in SharedPreferences instead
  return null;
}