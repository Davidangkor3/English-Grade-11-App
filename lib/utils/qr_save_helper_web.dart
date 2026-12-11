// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'package:flutter/services.dart';

/// Downloads the bundled ABA KHQR image directly in the browser so students
/// can open ABA Mobile -> Scan QR -> Upload from Gallery.
Future<String> saveAbaQrScreenshot({
  String assetPath = 'assets/aba_qr_pal_sophakdiy.jpg',
  String fileName = 'ABA_KHQR_SOPHAKDIY_PAL.jpg',
}) async {
  final byteData = await rootBundle.load(assetPath);
  final bytes = byteData.buffer.asUint8List();
  final blob = html.Blob([bytes], 'image/jpeg');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..style.display = 'none';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);
  return 'Downloads/$fileName';
}
