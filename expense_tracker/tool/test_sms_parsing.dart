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

  print('Testing SMS Parsing with RBL Bank message:');
  print('SMS Body: ${testSms.body}');
  print('Sender: ${testSms.sender}');
  print('');

  // Try to parse the SMS
  final parsed = smsParser.parseSmsMessage(testSms);

  if (parsed != null) {
    print('✅ SUCCESS! SMS was parsed successfully!');
    print('Parsed Details:');
    print('- Amount: ₹${parsed.amount}');
    print('- Transaction Type: ${parsed.transactionType}');
    print('- Bank Type: ${parsed.bankType}');
    print('- Account Number: ${parsed.accountNumber}');
    print('- Reference Number: ${parsed.referenceNumber}');
    print('- Confidence: ${(parsed.confidence * 100).toStringAsFixed(1)}%');
    print('- Requires Review: ${parsed.requiresReview}');
    print('- Matched Patterns: ${parsed.matchedPatterns}');
  } else {
    print('❌ FAILED! SMS could not be parsed.');
    print('This indicates that the parsing patterns need improvement.');
  }

  print('\n--- Testing Generic Parsing ---');

  // Test with another SMS format
  final testSms2 = SmsMessage(
    id: 'test_002',
    sender: 'RM-RBLBNK',
    body:
        "Dear Customer, Rs.500.00 has been debited from your account XX1234 on 25-Aug-25 for UPI transaction. Available balance: Rs.15000.00. For queries call 1800-xxx-xxxx",
    timestamp: DateTime.now(),
  );

  print('Testing with second SMS format:');
  print('SMS Body: ${testSms2.body}');
  print('Sender: ${testSms2.sender}');

  final parsed2 = smsParser.parseSmsMessage(testSms2);

  if (parsed2 != null) {
    print('✅ SUCCESS! Second SMS was also parsed!');
    print('- Amount: ₹${parsed2.amount}');
    print('- Transaction Type: ${parsed2.transactionType}');
    print('- Bank Type: ${parsed2.bankType}');
  } else {
    print('❌ Second SMS parsing failed');
  }
}
