import 'package:flutter_test/flutter_test.dart';
import 'package:spentree/core/sms_parser/sms_category_rules.dart';

void main() {
  group('SmsCategoryRules', () {
    test('applies the ordered ignore rules before category rules', () {
      expect(
        SmsCategoryRules.classify('UPI debited for trf to self'),
        SmsCategoryRule.ignore,
      );
      expect(
        SmsCategoryRules.classify('Credit card bill paid to CRED'),
        SmsCategoryRule.ignore,
      );
      expect(
        SmsCategoryRules.classify('ATM cash withdrawal declined'),
        SmsCategoryRule.ignore,
      );
      expect(
        SmsCategoryRules.classify('Amount blocked for IPO'),
        SmsCategoryRule.ignore,
      );
      expect(
        SmsCategoryRules.classify('ATM cash withdrawal Rs 2000'),
        SmsCategoryRule.atmWithdrawal,
      );
    });

    test('routes investment and insurance keywords', () {
      expect(
        SmsCategoryRules.classify('Rs 5000 towards TD payin debited'),
        SmsCategoryRule.investments,
      );
      expect(
        SmsCategoryRules.classify('SIP payment to mutual fund'),
        SmsCategoryRule.investments,
      );
      expect(
        SmsCategoryRules.classify('IPO allotted; amount debited Rs 15000'),
        SmsCategoryRule.investments,
      );
      expect(
        SmsCategoryRules.classify('LIC premium debit Rs 2000'),
        SmsCategoryRule.insurance,
      );
    });

    test('routes bills, charges, direct taxes, and individual transfers', () {
      expect(
        SmsCategoryRules.classify('Fastag recharge debited Rs 500'),
        SmsCategoryRule.bills,
      );
      expect(
        SmsCategoryRules.classify('Paytm wallet top-up Rs 300'),
        SmsCategoryRule.bills,
      );
      expect(
        SmsCategoryRules.classify('EMI paid Rs 3000'),
        SmsCategoryRule.bills,
      );
      expect(
        SmsCategoryRules.classify('NACH debit for loan repayment'),
        SmsCategoryRule.bills,
      );
      expect(
        SmsCategoryRules.classify('SMS alert charges Rs 100'),
        SmsCategoryRule.other,
      );
      expect(
        SmsCategoryRules.classify('GST payment challan paid'),
        SmsCategoryRule.bills,
      );
      expect(
        SmsCategoryRules.classify('Income tax challan paid'),
        SmsCategoryRule.bills,
      );
      expect(
        SmsCategoryRules.classify('UPI paid to Rahul Rs 1000'),
        SmsCategoryRule.people,
      );
    });

    test(
      'routes retirement and digital asset contributions to investments',
      () {
        expect(
          SmsCategoryRules.classify('PPF contribution Rs 1000'),
          SmsCategoryRule.investments,
        );
        expect(
          SmsCategoryRules.classify('Crypto purchase BTC Rs 500'),
          SmsCategoryRule.investments,
        );
      },
    );

    test('applies failure and category priority rules', () {
      expect(
        SmsCategoryRules.classify('UPI transaction declined for LIC premium'),
        SmsCategoryRule.ignore,
      );
      expect(
        SmsCategoryRules.classify('UPI debit for LIC premium'),
        SmsCategoryRule.insurance,
      );
      expect(
        SmsCategoryRules.classify('UPI payment for SIP'),
        SmsCategoryRule.investments,
      );
      expect(
        SmsCategoryRules.classify('IPO allotted, amount blocked for IPO'),
        SmsCategoryRule.ignore,
      );
      expect(SmsCategoryRules.classify('IPO allotted; funds credited'), isNull);
    });
  });
}
