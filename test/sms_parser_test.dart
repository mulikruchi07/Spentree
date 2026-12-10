import 'package:flutter_test/flutter_test.dart';
import 'package:spentree/core/sms_parser/bank_parser_factory.dart';
import 'package:spentree/core/sms_parser/parsed_sms_transaction.dart';
import 'package:spentree/core/sms_parser/transaction_hasher.dart';

void main() {
  group('BankParserFactory', () {
    test('parses debits and credits without importing credits as expenses', () {
      final debit = BankParserFactory.parse(
        sender: 'VM-HDFCBK',
        body:
            'Rs. 250.00 debited from A/c XX1234 to SWIGGY UPI Ref 123456789012',
        timestamp: DateTime.utc(2025, 1, 1),
      );
      final credit = BankParserFactory.parse(
        sender: 'VM-HDFCBK',
        body: 'Rs. 250.00 credited to A/c XX1234 from ABC',
        timestamp: DateTime.utc(2025, 1, 1),
      );

      expect(debit?.type, SmsTransactionType.debit);
      expect(debit?.amount, 250);
      expect(debit?.transactionHash, isNotEmpty);
      expect(credit?.type, SmsTransactionType.credit);
    });

    test('captures complete amounts with more than three digits', () {
      final ungrouped = BankParserFactory.parse(
        sender: 'VM-HDFCBK',
        body: 'Rs. 1921 debited from A/c XX1234',
        timestamp: DateTime.utc(2025, 1, 1),
      );
      final grouped = BankParserFactory.parse(
        sender: 'VM-HDFCBK',
        body: 'Rs. 12,34,567.89 debited from A/c XX1234',
        timestamp: DateTime.utc(2025, 1, 1),
      );

      expect(ungrouped?.amount, 1921);
      expect(grouped?.amount, 1234567.89);
    });

    test('normalizes payment-to prefixes from receiver names', () {
      final withPrefix = BankParserFactory.parse(
        sender: 'VM-HDFCBK',
        body: 'Rs. 250.00 debited to Payment to Receivername via UPI',
        timestamp: DateTime.utc(2025, 1, 1, 10),
      );
      final withoutPrefix = BankParserFactory.parse(
        sender: 'VM-HDFCBK',
        body: 'Rs. 250.00 debited to Receivername via UPI',
        timestamp: DateTime.utc(2025, 1, 1, 10),
      );

      expect(withPrefix?.merchant, 'Receivername');
      expect(withPrefix?.merchant, withoutPrefix?.merchant);
      expect(withPrefix?.transactionHash, withoutPrefix?.transactionHash);
    });
  });

  group('TransactionHasher', () {
    test('uses the bank reference for a stable transaction fingerprint', () {
      String hashAt(DateTime timestamp) => TransactionHasher.generateHash(
        bankName: 'HDFC Bank',
        type: SmsTransactionType.debit,
        amount: 250,
        timestamp: timestamp,
        accountNumber: '1234',
        referenceNo: '123456789012',
      );

      expect(
        hashAt(DateTime.utc(2025, 1, 1)),
        hashAt(DateTime.utc(2025, 1, 2)),
      );
    });

    test('uses 15-minute buckets when a reference is unavailable', () {
      String hashAt(DateTime timestamp, {String? merchant}) =>
          TransactionHasher.generateHash(
            bankName: 'HDFC Bank',
            type: SmsTransactionType.debit,
            amount: 250,
            timestamp: timestamp,
            accountNumber: '1234',
            merchant: merchant,
          );

      expect(
        hashAt(DateTime.utc(2025, 1, 1, 10)),
        hashAt(DateTime.utc(2025, 1, 1, 10, 14)),
      );
      expect(
        hashAt(DateTime.utc(2025, 1, 1, 10)),
        isNot(hashAt(DateTime.utc(2025, 1, 1, 10, 15))),
      );
      expect(
        hashAt(
          DateTime.utc(2025, 1, 1, 10),
          merchant: 'Payment to Receivername',
        ),
        hashAt(DateTime.utc(2025, 1, 1, 10), merchant: 'Receivername'),
      );
      expect(
        hashAt(DateTime.utc(2025, 1, 1, 10), merchant: 'Receivername'),
        isNot(
          hashAt(DateTime.utc(2025, 1, 1, 10), merchant: 'Another merchant'),
        ),
      );
    });
  });
}
