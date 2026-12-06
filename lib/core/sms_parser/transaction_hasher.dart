import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'parsed_sms_transaction.dart';

class TransactionHasher {
  static String generateMessageHash({
    required String sender,
    required String body,
    required int timestamp,
  }) {
    final normalizedSender = sender.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    return sha256
        .convert(utf8.encode('$normalizedSender|$timestamp|$body'))
        .toString();
  }

  static String generatePreviousFallbackHash({
    required String bankName,
    required SmsTransactionType type,
    required double amount,
    required DateTime timestamp,
    String? accountNumber,
    String? referenceNo,
  }) {
    if (referenceNo != null && referenceNo.isNotEmpty) {
      return generateHash(
        bankName: bankName,
        type: type,
        amount: amount,
        timestamp: timestamp,
        accountNumber: accountNumber,
        referenceNo: referenceNo,
      );
    }

    final normalizedBank = bankName.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final normalizedAmount = amount.toStringAsFixed(2);
    final account = (accountNumber ?? 'unknown').padLeft(4, '0');
    final bucket = timestamp.millisecondsSinceEpoch ~/ (15 * 60 * 1000);
    final rawKey =
        '$normalizedBank|$account|${type.name}|$normalizedAmount|win:$bucket';
    return sha256.convert(utf8.encode(rawKey)).toString();
  }

  static String generateHash({
    required String bankName,
    required SmsTransactionType type,
    required double amount,
    required DateTime timestamp,
    String? accountNumber,
    String? referenceNo,
    String? merchant,
  }) {
    final normalizedBank = bankName.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final normalizedAmount = amount.toStringAsFixed(2);
    final account = (accountNumber ?? 'unknown').padLeft(4, '0');

    if (referenceNo != null && referenceNo.isNotEmpty) {
      final rawKey =
          '$normalizedBank|$account|${type.name}|$normalizedAmount|ref:$referenceNo';
      return sha256.convert(utf8.encode(rawKey)).toString();
    }

    final normalizedMerchant = (merchant ?? 'unknown')
        .replaceFirst(
          RegExp(
            r'^\s*(?:(?:upi|imps|neft|rtgs)\s+)?(?:payment|paid|sent|transfer(?:red)?|trf)\s+to\b\s*[:\-]?\s*',
            caseSensitive: false,
          ),
          '',
        )
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    final bucket = timestamp.millisecondsSinceEpoch ~/ (15 * 60 * 1000);
    final rawKey =
        '$normalizedBank|$account|${type.name}|$normalizedAmount|merchant:$normalizedMerchant|win:$bucket';
    return sha256.convert(utf8.encode(rawKey)).toString();
  }
}
