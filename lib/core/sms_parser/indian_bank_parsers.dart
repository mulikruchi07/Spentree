import 'base_indian_bank_parser.dart';

class HDFCBankParser extends BaseIndianBankParser {
  @override
  String get bankName => 'HDFC Bank';

  @override
  bool canParse(String sender, String body) =>
      sender.toUpperCase().contains('HDFC') ||
      body.toUpperCase().contains('HDFC BANK');

  @override
  String? extractMerchant(String body) {
    final match = RegExp(
      r'\bTo\s+([A-Za-z0-9 &._-]+?)\s+On\s+\d{2}',
      caseSensitive: false,
    ).firstMatch(body);
    return match?.group(1) ?? super.extractMerchant(body);
  }
}

class SBIBankParser extends BaseIndianBankParser {
  @override
  String get bankName => 'State Bank of India';

  @override
  bool canParse(String sender, String body) =>
      RegExp(r'SBI|SBIPSG|SBIUPI', caseSensitive: false).hasMatch(sender) ||
      body.toUpperCase().contains('SBI');

  @override
  String? extractMerchant(String body) {
    final match = RegExp(
      r'trf\s+to\s+([A-Za-z0-9 &._-]+?)\s+(?:Ref|UPI|on)',
      caseSensitive: false,
    ).firstMatch(body);
    return match?.group(1) ?? super.extractMerchant(body);
  }
}

class ICICIBankParser extends BaseIndianBankParser {
  @override
  String get bankName => 'ICICI Bank';

  @override
  bool canParse(String sender, String body) =>
      sender.toUpperCase().contains('ICICI') ||
      body.toUpperCase().contains('ICICI');

  @override
  String? extractMerchant(String body) {
    final match = RegExp(
      r';\s*([A-Za-z0-9 &._-]+?)\s+credited',
      caseSensitive: false,
    ).firstMatch(body);
    return match?.group(1) ?? super.extractMerchant(body);
  }
}

class AxisBankParser extends BaseIndianBankParser {
  @override
  String get bankName => 'Axis Bank';

  @override
  bool canParse(String sender, String body) =>
      sender.toUpperCase().contains('AXIS') ||
      body.toUpperCase().contains('AXIS BANK');
}

class KotakBankParser extends BaseIndianBankParser {
  @override
  String get bankName => 'Kotak Mahindra Bank';

  @override
  bool canParse(String sender, String body) =>
      sender.toUpperCase().contains('KOTAK') ||
      body.toUpperCase().contains('KOTAK');
}

class GenericIndianBankParser extends BaseIndianBankParser {
  final String _detectedBank;

  GenericIndianBankParser([this._detectedBank = 'Bank']);

  @override
  String get bankName => _detectedBank;

  @override
  bool canParse(String sender, String body) => true;
}
