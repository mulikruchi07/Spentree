class CompiledPatterns {
  // Handles Rs., INR, ₹, and double prefixes like "Rs. INR 500.00"
  static final RegExp amountRegex = RegExp(
    r'(?:rs\.?|inr|₹)\s*(?:inr|rs\.?)?\s*([0-9]{1,3}(?:,[0-9]{2,3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp fallbackAmountRegex = RegExp(
    r'(?:debited|credited|spent|paid|sent|received|withdrawn|trf|wdl|prch|txn|\bdr\.?)\s*(?:by|for|with|of|rs\.?|inr|₹|[a-z0-9\-]+\s+)?\s*([0-9,]+(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );

  // Includes "Dr." shorthand, POS, EMI, and bank transfer verbs
  static final RegExp debitKeywords = RegExp(
    r'(?:\b(?:debited|deducted|spent|paid|sent|withdrawn|withdrawal|debited\s*by|premium\s+debit|trf\s*to|transferred\s*to|purchase|pos\s*txn|pos|imps|neft|rtgs|charged|txn\s*of|emi\s*of|bill\s*payment)\b|\bdr\.?(?=\s|$|[0-9]))',
    caseSensitive: false,
  );

  // Avoids false-matching "credit card" as an inflow credit
  static final RegExp creditKeywords = RegExp(
    r'\b(credited|received|deposited|refund|cashback|reversed|reversal|trf\s*from|added|\bcr\.?)\b',
    caseSensitive: false,
  );

  // Filters OTPs, intent/collect requests, failures, and statements
  static final RegExp ignoreKeywords = RegExp(
    r'\b(otp|one\s*time\s*password|verification\s*code|is\s*your\s*secret|do\s*not\s*share|auth\s*code|failed|declined|unsuccessful|bounced|insufficient|rejected|could\s*not|returned|limit\s*is\s*less|unauthorized|will\s*be\s*debited|has\s*requested\s*money|requested\s*money|collect\s*request|scheduled\s*for|due\s*on|due\s*by|minimum\s*due|statement|emi\s*offer|pre-approved|loan\s*offer)\b',
    caseSensitive: false,
  );

  // Mandate setup pings (ignored ONLY when amount is ₹1 or ₹2 in BaseIndianBankParser)
  static final RegExp mandateSetupKeywords = RegExp(
    r'\b(mandate\s*registered|mandate\s*setup|e-mandate\s*authorized|autopay\s*setup|standing\s*instruction\s*registered)\b',
    caseSensitive: false,
  );

  static final RegExp accountRegex = RegExp(
    r'(?:a\/c|acct|account|card)\s*(?:no\.?|ending|with|x+|\*+)?\s*[x*]*([0-9]{3,4})\b',
    caseSensitive: false,
  );

  static final RegExp balanceRegex = RegExp(
    r'(?:avl\.?\s*bal|available\s*bal(?:ance)?|bal(?:ance)?|clr\s*bal)\s*(?:is|:|-|rs\.?|inr|₹)*\s*(?:rs\.?|inr|₹)?\s*([0-9,]+(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp referenceRegex = RegExp(
    r'(?:upi\s*ref(?:\s*no\.?)?|utr|ref(?:\s*no\.?)?|rrn|imps|txn\s*id)[:\s#-]*([0-9]{8,16})',
    caseSensitive: false,
  );

  static final RegExp upiVpaRegex = RegExp(
    r'\b([a-zA-Z0-9._-]+@[a-zA-Z]{2,})\b',
  );

  static final List<RegExp> merchantPatterns = [
    RegExp(
      r'(?:to|towards|at|for|in\s*favour\s*of|for\s*upi\s*payment\s*to|spent\s*on\s*card\s*xx\d+\s*at)\s+([A-Za-z0-9 &._-]{2,35}?)(?=\s*(?:on|via|ref|rrn|upi|utr|avl|bal|limit|seq|card|a\/c|ending|statement|\.|,|;|\(|$))',
      caseSensitive: false,
    ),
    RegExp(
      r'(?:info|vpa|by|merchnt|merchant)\s*[:/-]\s*(?:upi[/:-])?([A-Za-z0-9 @&._-]{2,35}?)(?=\s*(?:on|ref|rrn|utr|avl|bal|\.|,|;|$))',
      caseSensitive: false,
    ),
  ];
}
