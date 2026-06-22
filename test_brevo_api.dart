import 'dart:convert';
import 'dart:io';

void main() async {
  final url = Uri.parse('https://api.brevo.com/v3/smtp/email');
  final headers = {
    'accept': 'application/json',
    'api-key': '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',
    'content-type': 'application/json',
  };
  
  final body = jsonEncode({
    "sender": {
      "name": "Madhuri's Kitchen",
      "email": "herambh.info@gmail.com"
    },
    "to": [
      {
        "email": "herambh.info@gmail.com",
        "name": "Test User"
      }
    ],
    "subject": "Test API",
    "htmlContent": "<p>Test API message</p>"
  });

  final request = await HttpClient().postUrl(url);
  headers.forEach((k, v) => request.headers.add(k, v));
  request.write(body);
  
  final response = await request.close();
  final responseBody = await response.transform(utf8.decoder).join();
  
  print('Status: ' + response.statusCode.toString());
  print('Body: ' + responseBody);
}
