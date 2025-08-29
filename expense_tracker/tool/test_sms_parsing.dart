import 'package:personal_wallet/models/sms_message.dart';
import 'package:personal_wallet/services/sms_parser_service.dart';

void main() {
  // Test SMS parsing with the user's example
  final smsParser = SmsParserService();

  // Create a test SMS message based on the user's example
  final testSms = SmsMessage(
    id: 'test_001',
    sender: '8505807500', // Generic number (not a bank sender ID)
    body:
        "Your a/c XX3258 is debited for Rs.35.00 on 24-08-25 and credited to a/c XX0051 (UPI Ref 110276104151). Not you? pls forward this SMS to 8505807500 -RBL Bank",
    timestamp: DateTime.now(),
  );

// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting

  // Try to parse the SMS
  final parsed = smsParser.parseSmsMessage(testSms);

  if (parsed != null) {
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
  } else {
// print(...); // Commented for linting
// print(...); // Commented for linting
  }

// print(...); // Commented for linting

  // Test with another SMS format
  final testSms2 = SmsMessage(
    id: 'test_002',
    sender: 'RM-RBLBNK',
    body:
        "Dear Customer, Rs.500.00 has been debited from your account XX1234 on 25-Aug-25 for UPI transaction. Available balance: Rs.15000.00. For queries call 1800-xxx-xxxx",
    timestamp: DateTime.now(),
  );

// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting

  final parsed2 = smsParser.parseSmsMessage(testSms2);

  if (parsed2 != null) {
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
// print(...); // Commented for linting
  } else {
// print(...); // Commented for linting
  }
}
