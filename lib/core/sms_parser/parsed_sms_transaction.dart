enum SmsTransactionType { debit, credit, unknown }

enum SmsAccountType { bankAccount, creditCard, debitCard, upi, wallet, unknown }

class ParsedSmsTransaction {
  final String bankName;
  final SmsTransactionType type;
  final double amount;
  final String currency;
  final SmsAccountType accountType;
  final String? accountNumber;
  final String? merchant;
  final String? referenceNo;
  final double? availableBalance;
  final DateTime timestamp;
  final String rawBody;
  final String sender;
  final String transactionHash;

  const ParsedSmsTransaction({
    required this.bankName,
    required this.type,
    required this.amount,
    this.currency = 'INR',
    this.accountType = SmsAccountType.unknown,
    this.accountNumber,
    this.merchant,
    this.referenceNo,
    this.availableBalance,
    required this.timestamp,
    required this.rawBody,
    required this.sender,
    required this.transactionHash,
  });

  bool get isValid =>
      type != SmsTransactionType.unknown && amount > 0 && !amount.isNaN;
}
