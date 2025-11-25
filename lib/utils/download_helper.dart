import 'dart:typed_data';
import 'package:flutter/foundation.dart';

// Conditional imports for platform-specific implementations
import 'download_helper_io.dart' if (dart.library.html) 'download_helper_web.dart';

// Universal download function that works for both web and mobile
Future<void> downloadFile(Uint8List bytes, String fileName) async {
  if (kIsWeb) {
    // Web download implementation
    downloadFileWeb(bytes, fileName);
  } else {
    // Mobile download implementation
    final path = await saveFileToDevice(bytes, fileName);
    print('File saved to: $path');
  }
}