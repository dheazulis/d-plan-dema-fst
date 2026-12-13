import 'dart:typed_data';

import 'pdf_download_stub.dart'
    if (dart.library.html) 'pdf_download_web.dart' as platform;

Future<void> downloadPdf(
  Uint8List bytes,
  String filename,
) {
  return platform.downloadPdf(bytes, filename);
}
