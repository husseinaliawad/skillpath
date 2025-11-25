import 'dart:typed_data';
import 'dart:html' as html;

void downloadFileWeb(Uint8List bytes, String fileName) {
  try {
    // Determine MIME type based on file extension
    String mimeType = 'application/octet-stream';
    final extension = fileName.toLowerCase().split('.').last;
    
    switch (extension) {
      case 'pdf':
        mimeType = 'application/pdf';
        break;
      case 'jpg':
      case 'jpeg':
        mimeType = 'image/jpeg';
        break;
      case 'png':
        mimeType = 'image/png';
        break;
      case 'txt':
        mimeType = 'text/plain';
        break;
    }
    
    final blob = html.Blob([bytes], mimeType);
    final url = html.Url.createObjectUrl(blob);
    final anchor = html.AnchorElement(href: url)
      ..style.display = 'none'
      ..download = fileName;
    
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  } catch (e) {
    print('Web download error: $e');
    throw Exception('Failed to download file on web: $e');
  }
}

Future<String> saveFileToDevice(Uint8List bytes, String fileName) async {
  throw UnimplementedError('Use downloadFileWeb instead');
}

// Universal download function
Future<void> downloadFile(Uint8List bytes, String fileName) async {
  downloadFileWeb(bytes, fileName);
}