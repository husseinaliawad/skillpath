import 'dart:typed_data';
import 'file_io_helper_stub.dart' 
  if (dart.library.io) 'file_io_helper_io.dart'
  if (dart.library.html) 'file_io_helper_web.dart';

Future<Uint8List?> readFileIO(String filePath) async {
  return await readFileIOImpl(filePath);
}