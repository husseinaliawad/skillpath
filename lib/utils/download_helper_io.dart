import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

void downloadFileWeb(Uint8List bytes, String fileName) {
  throw UnimplementedError('Use saveFileToDevice instead');
}

Future<String> saveFileToDevice(Uint8List bytes, String fileName) async {
  try {
    // Try to get the downloads directory (Android)
    Directory? directory;
    if (Platform.isAndroid) {
      directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }
    } else {
      directory = await getApplicationDocumentsDirectory();
    }
    
    if (directory != null) {
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      return file.path;
    }
    
    throw Exception('Could not access storage directory');
  } catch (e) {
    throw Exception('Failed to save file: $e');
  }
}

// Universal download function
Future<void> downloadFile(Uint8List bytes, String fileName) async {
  final path = await saveFileToDevice(bytes, fileName);
  print('File saved to: $path');
}