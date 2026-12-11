import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Saves the bundled ABA KHQR image to the device Downloads/Documents folder
/// so students can open ABA Mobile -> Scan QR -> Upload from Gallery.
Future<String> saveAbaQrScreenshot({
  String assetPath = 'assets/aba_qr_pal_sophakdiy.jpg',
  String fileName = 'ABA_KHQR_SOPHAKDIY_PAL.jpg',
}) async {
  final byteData = await rootBundle.load(assetPath);
  final bytes = byteData.buffer.asUint8List();

  if (Platform.isAndroid) {
    for (final dirPath in const [
      '/storage/emulated/0/Pictures',
      '/storage/emulated/0/Download',
    ]) {
      try {
        final dir = Directory(dirPath);
        if (await dir.exists()) {
          final outFile = File('$dirPath/$fileName');
          await outFile.writeAsBytes(bytes, flush: true);
          return dirPath.endsWith('Pictures')
              ? 'Gallery (Pictures/$fileName)'
              : 'Downloads/$fileName';
        }
      } catch (_) {}
    }
    final extDir = await getExternalStorageDirectory();
    if (extDir != null) {
      final outFile = File('${extDir.path}/$fileName');
      await outFile.writeAsBytes(bytes, flush: true);
      return outFile.path;
    }
  }

  final docDir = await getApplicationDocumentsDirectory();
  final outFile = File('${docDir.path}${Platform.pathSeparator}$fileName');
  await outFile.writeAsBytes(bytes, flush: true);
  return outFile.path;
}
