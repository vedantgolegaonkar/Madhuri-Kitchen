import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

void main() async {
  final smtpServer = SmtpServer(
    'smtp-relay.brevo.com',
    port: 587,
    ssl: false,
    username: 'herambh.info@gmail.com',
    password: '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',
  );

  final message = Message()
    ..from = Address('herambh.info@gmail.com', "Madhuri's Kitchen")
    ..recipients.add('herambh.info@gmail.com')
    ..subject = 'Test'
    ..text = 'Test message';

  try {
    print('Sending...');
    await send(message, smtpServer);
    print('Sent successfully');
  } catch (e) {
    print('Error: $e');
  }
}
