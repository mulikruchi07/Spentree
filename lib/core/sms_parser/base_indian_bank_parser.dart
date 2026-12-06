import 'compiled_patterns.dart';
import 'parsed_sms_transaction.dart';
import 'transaction_hasher.dart';

abstract class BaseIndianBankParser {
  String get bankName;

  bool canParse(String sender, String body);

  ParsedSmsTransaction? parse(String sender, String body, DateTime timestamp) {
    final cleanedBody = _normalizeText(body);
    if (CompiledPatterns.ignoreKeywords.hasMatch(cleanedBody)) return null;

    final type = extractTransactionType(cleanedBody);
    if (type == SmsTransactionType.unknown) return null;

    final amount = extractAmount(cleanedBody);
    if (amount == null || amount <= 0) return null;

    // Ignore ₹1 / ₹2 UPI AutoPay & e-mandate verification pings
    if ((amount == 1.0 || amount == 2.0) &&
        CompiledPatterns.mandateSetupKeywords.hasMatch(cleanedBody)) {
      return null;
    }

    final accountNumber = extractAccountNumber(cleanedBody);
    final accountType = extractAccountType(cleanedBody);
    final referenceNo = extractReferenceNo(cleanedBody);
    final merchant = cleanMerchantName(extractMerchant(cleanedBody));
    final balance = extractBalance(cleanedBody);

    final hash = TransactionHasher.generateHash(
      bankName: bankName,
      type: type,
      amount: amount,
      timestamp: timestamp,
      accountNumber: accountNumber,
      referenceNo: referenceNo,
      merchant: merchant,
    );

    final parsed = ParsedSmsTransaction(
      bankName: bankName,
      type: type,
      amount: amount,
      accountType: accountType,
      accountNumber: accountNumber,
      merchant: merchant,
      referenceNo: referenceNo,
      availableBalance: balance,
      timestamp: timestamp,
      rawBody: body,
      sender: sender,
      transactionHash: hash,
    );

    return parsed.isValid ? parsed : null;
  }

  String _normalizeText(String text) =>
      text.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  SmsTransactionType extractTransactionType(String body) {
    // Strip "credit card" before checking credit keywords so card spends aren't misread
    final sanitizedForCredit = body.replaceAll(
      RegExp(r'credit\s*card', caseSensitive: false),
      '',
    );

    final debitMatch = CompiledPatterns.debitKeywords.firstMatch(body);
    final creditMatch = CompiledPatterns.creditKeywords.firstMatch(
      sanitizedForCredit,
    );

    if (debitMatch != null && creditMatch != null) {
      return debitMatch.start < creditMatch.start
          ? SmsTransactionType.debit
          : SmsTransactionType.credit;
    }
    if (debitMatch != null) return SmsTransactionType.debit;
    if (creditMatch != null) return SmsTransactionType.credit;
    return SmsTransactionType.unknown;
  }

  double? extractAmount(String body) {
    final match =
        CompiledPatterns.amountRegex.firstMatch(body) ??
        CompiledPatterns.fallbackAmountRegex.firstMatch(body);
    final number = match?.group(1)?.replaceAll(',', '');
    return number == null ? null : double.tryParse(number);
  }

  String? extractAccountNumber(String body) =>
      CompiledPatterns.accountRegex.firstMatch(body)?.group(1);

  SmsAccountType extractAccountType(String body) {
    final lower = body.toLowerCase();
    if (lower.contains('credit card') || lower.contains('cc ')) {
      return SmsAccountType.creditCard;
    }
    if (lower.contains('debit card') || lower.contains('dc ')) {
      return SmsAccountType.debitCard;
    }
    if (lower.contains('upi')) return SmsAccountType.upi;
    if (lower.contains('wallet') ||
        lower.contains('paytm') ||
        lower.contains('amazon pay')) {
      return SmsAccountType.wallet;
    }
    if (lower.contains('a/c') ||
        lower.contains('acct') ||
        lower.contains('account')) {
      return SmsAccountType.bankAccount;
    }
    return SmsAccountType.unknown;
  }

  String? extractReferenceNo(String body) =>
      CompiledPatterns.referenceRegex.firstMatch(body)?.group(1);

  double? extractBalance(String body) {
    final number = CompiledPatterns.balanceRegex
        .firstMatch(body)
        ?.group(1)
        ?.replaceAll(',', '');
    return number == null ? null : double.tryParse(number);
  }

  String? extractMerchant(String body) {
    for (final pattern in CompiledPatterns.merchantPatterns) {
      final merchant = pattern.firstMatch(body)?.group(1);
      if (merchant != null) return merchant;
    }
    final vpa = CompiledPatterns.upiVpaRegex.firstMatch(body)?.group(1);
    if (vpa != null) return vpa;

    // Cooperative bank / POS fallbacks preserved from original Spentree parser
    final lower = body.toLowerCase();
    if (lower.contains('pos')) return 'POS Transaction';
    if (lower.contains('td payin')) return 'Term Deposit Pay-In';
    final coopMatch = RegExp(
      r'([a-zA-Z\s\-]+(?:\sbranch|\satm|\spos))',
      caseSensitive: false,
    ).firstMatch(body);
    return coopMatch?.group(1);
  }

  String? cleanMerchantName(String? raw) {
    if (raw == null) return null;
    final cleaned = raw
        .replaceFirst(
          RegExp(
            r'^\s*(?:(?:upi|imps|neft|rtgs)\s+)?(?:payment|paid|sent|transfer(?:red)?|trf)\s+to\b\s*[:\-]?\s*',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(
          RegExp(
            r'\b(upi|imps|neft|rtgs|ref|no|txn|info|vpa)\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'^[:\s/-]+|[:\s/-]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length < 2 || RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
      return null;
    }
    return cleaned;
  }
}
