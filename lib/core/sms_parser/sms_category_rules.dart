enum SmsCategoryRule {
  ignore,
  atmWithdrawal,
  investments,
  insurance,
  bills,
  other,
  people,
}

class SmsCategoryRules {
  static SmsCategoryRule? classify(String body) {
    final text = body.toLowerCase();

    if (_matchesAny(text, const [
      'failed txn',
      'txn failed',
      'transaction declined',
      'declined',
      'reversal',
      'amount reversed',
      'refund',
      'unsuccessful',
      'bounced',
    ])) {
      return SmsCategoryRule.ignore;
    }

    if (_matchesAny(text, const [
      'trf to self',
      'transfer to self',
      'own a/c',
      'own account',
      'linked a/c',
      'neft to self',
      'imps to own account',
      'imps to own',
    ])) {
      return SmsCategoryRule.ignore;
    }

    if (_matchesAny(text, const [
      'cc bill payment',
      'cc bill',
      'credit card bill',
      'cred club',
      'cred',
      'cheq',
      'sbi card payment',
      'hdfc card bill',
      'icici card payment',
      'axis card payment',
    ])) {
      return SmsCategoryRule.ignore;
    }

    if (_matchesAny(text, const [
      'amount blocked for ipo',
      'lien marked',
      'lien created',
      'asba',
      'amount unblocked',
      'unallocated',
      'not allotted',
    ])) {
      return SmsCategoryRule.ignore;
    }

    if (_matchesAny(text, const [
      'atm wdl',
      'atm cash',
      'cash withdrawal',
      'nfs',
      'atm txn',
      'withdrawn at atm',
    ])) {
      return SmsCategoryRule.atmWithdrawal;
    }

    if (_matchesAny(text, const [
      'towards td payin',
      'towards rd drawdown',
      'td payin',
      'rd drawdown',
      'fd sweep',
      'auto sweep to fd',
      'mod sweep',
      'term deposit',
      'recurring deposit',
    ])) {
      return SmsCategoryRule.investments;
    }

    if (_matchesAny(text, const [
      'nse',
      'bse',
      'cdsl',
      'nsdl',
      'iccl',
      'indian clearing corp',
      'groww',
      'zerodha',
      'upstox',
      'angel one',
      'indmoney',
      'kuvera',
      'coin',
      'mf utility',
      'sip',
      'mutual fund',
      'sgb',
      'sovereign gold',
      'digital gold',
    ])) {
      return SmsCategoryRule.investments;
    }

    if (_matchesAny(text, const [
      'paytm wallet',
      'amazon pay balance',
      'fastag recharge',
      'fastag',
      'ncmc',
      'bmrcl',
      'metro recharge',
    ])) {
      return SmsCategoryRule.bills;
    }

    if (_matchesAny(text, const [
      'ach dr',
      'nach',
      'ecs',
      'emi',
      'bajaj finance',
      'hdfc loan',
      'simpl',
      'lazypay',
      'loan repayment',
    ])) {
      return SmsCategoryRule.bills;
    }

    if (_matchesAny(text, const ['gst payment'])) {
      return SmsCategoryRule.bills;
    }

    if (_matchesAny(text, const [
      'sms alert charges',
      'sms alert charge',
      'amc',
      'minimum balance',
      'amb charges',
      'amb charge',
      'gst',
      'markup fee',
      'cheque bounce charges',
      'cheque bounce',
      'bank charge',
    ])) {
      return SmsCategoryRule.other;
    }

    if (_matchesAny(text, const ['ipo allotted', 'ipo allotment']) &&
        _matchesAny(text, const ['debit', 'debited', 'deducted', 'paid'])) {
      return SmsCategoryRule.investments;
    }

    if (_matchesAny(text, const [
      'ppf contribution',
      'ppf',
      'nps contr',
      'nps',
      'apy',
      'atal pension',
      'national pension',
      'pension contribution',
      'pli',
    ])) {
      return SmsCategoryRule.investments;
    }

    if (_matchesAny(text, const [
      'lic premium',
      'lic',
      'life insurance',
      'policy premium',
      'sbi life',
      'hdfc life',
      'icici pru',
      'max life',
      'bajaj allianz',
      'tata aia',
      'star health',
      'health insurance',
      'vehicle insurance',
      'motor insurance',
      'home insurance',
      'premium debit',
    ])) {
      return SmsCategoryRule.insurance;
    }

    if (_matchesAny(text, const [
      'coindcx',
      'coinswitch',
      'wazirx',
      'binance',
      'crypto purchase',
      'crypto',
      'btc',
      'eth',
    ])) {
      return SmsCategoryRule.investments;
    }

    if (_matchesAny(text, const [
      'income tax',
      'itd',
      'tin',
      'challan',
      'municipal tax',
      'property tax',
    ])) {
      return SmsCategoryRule.bills;
    }

    if (_matchesAny(text, const [
      'upi',
      'imps',
      'neft',
      'rtgs',
      'paid to',
      'transfer to',
      'fund transfer',
      'vpa',
    ])) {
      return SmsCategoryRule.people;
    }

    return null;
  }

  static bool _matchesAny(String text, List<String> phrases) {
    return phrases.any((phrase) {
      final expression = phrase.split(' ').map(RegExp.escape).join(r'\s+');
      return RegExp('(^|[^a-z0-9])$expression([^a-z0-9]|\$)').hasMatch(text);
    });
  }
}
