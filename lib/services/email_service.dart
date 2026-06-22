import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class EmailService {
  static const String _apiUrl = 'https://api.brevo.com/v3/smtp/email';
  static const String _apiKey = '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';
  static const String _senderEmail = 'herambh.info@gmail.com';
  static const String _senderName = "Madhuri's Kitchen";

  /// Sends the 6-digit OTP to the recipient email address.
  static Future<bool> sendOtpEmail(String recipientEmail, String otp) async {
    if (_apiKey.isEmpty) {
      debugPrint('WARNING: API key not configured.');
      debugPrint('Dev OTP code for registration is: $otp');
      return false;
    }

    final headers = {
      'accept': 'application/json',
      'api-key': _apiKey,
      'content-type': 'application/json',
    };

    final body = jsonEncode({
      "sender": {
        "name": _senderName,
        "email": _senderEmail,
      },
      "to": [
        {
          "email": recipientEmail,
        }
      ],
      "subject": "Madhuri's Kitchen Registration OTP",
      "htmlContent": '''
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 8px;">
          <h2 style="color: #E65100; text-align: center;">Madhuri's Kitchen</h2>
          <hr style="border: 0; border-top: 1px solid #eeeeee;">
          <p>Hello,</p>
          <p>Thank you for registering with Madhuri's Kitchen. Please use the following 6-digit One-Time Password (OTP) to complete your verification:</p>
          <div style="background-color: #FDF2E9; padding: 15px; text-align: center; font-size: 28px; font-weight: bold; letter-spacing: 6px; color: #E65100; margin: 20px 0; border-radius: 6px; border: 1px solid #FED7B6;">
            $otp
          </div>
          <p>If you did not initiate this request, you can safely ignore this email.</p>
          <p style="color: #777; font-size: 12px;">This is an automated security email. Please do not reply directly to this message.</p>
        </div>
      '''
    });

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('Email OTP sent successfully to $recipientEmail');
        return true;
      } else {
        debugPrint('Failed to send email OTP: \${response.statusCode} - \${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error sending email OTP to $recipientEmail: $e');
      return false;
    }
  }
}
