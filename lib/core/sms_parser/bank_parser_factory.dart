import 'base_indian_bank_parser.dart';
import 'indian_bank_parsers.dart';
import 'parsed_sms_transaction.dart';

class BankParserFactory {
  static final List<BaseIndianBankParser> _parsers = [
    HDFCBankParser(),
    SBIBankParser(),
    ICICIBankParser(),
    AxisBankParser(),
    KotakBankParser(),
  ];

  static ParsedSmsTransaction? parse({
    required String sender,
    required String body,
    required DateTime timestamp,
  }) {
    final cleanSender = _extractSenderCode(sender);

    for (final parser in _parsers) {
      if (parser.canParse(cleanSender, body)) {
        final result = parser.parse(sender, body, timestamp);
        if (result != null) return result;
      }
    }

    final fallbackBankName = cleanSender.isNotEmpty ? cleanSender : 'Bank';
    return GenericIndianBankParser(
      fallbackBankName,
    ).parse(sender, body, timestamp);
  }

  static String _extractSenderCode(String sender) {
    final dltMatch = RegExp(
      r'^[A-Z]{2}-([A-Z0-9]{3,8})(?:-[A-Z])?$',
      caseSensitive: false,
    ).firstMatch(sender.trim());
    if (dltMatch != null) return dltMatch.group(1)!.toUpperCase();
    return sender.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  }
}
