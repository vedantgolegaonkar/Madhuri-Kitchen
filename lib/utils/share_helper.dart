import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ShareHelper {
  /// Shares a PDF file using the native share dialog (which includes WhatsApp, Email, etc.)
  static Future<void> sharePdfBytes({
    required Uint8List bytes,
    required String filename,
    String text = 'Here is your Quotation',
  }) async {
    // Save bytes to a temporary directory so we can share it as a file
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$filename.pdf');
    await file.writeAsBytes(bytes);

    // Share the file
    final xFile = XFile(file.path, mimeType: 'application/pdf');
    // ignore: deprecated_member_use
    await Share.shareXFiles([xFile], text: text);
  }

  /// Directly opens WhatsApp with a pre-filled text message.
  /// (Note: WhatsApp URL scheme does not support attaching files directly, so we use Share.shareXFiles for PDFs)
  static Future<void> openWhatsAppWithText(String phone, String text) async {
    // Remove any non-numeric characters from the phone number
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final url = Uri.parse('whatsapp://send?phone=$cleanPhone&text=${Uri.encodeComponent(text)}');
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw Exception('Could not launch WhatsApp. Is it installed?');
    }
  }
}
