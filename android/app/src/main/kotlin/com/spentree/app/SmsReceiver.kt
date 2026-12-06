package com.spentree.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetBackgroundIntent

class SmsReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
            val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
            val hasRelevantTransaction = messages.any { message ->
                val body = message.displayMessageBody ?: return@any false
                classify(body) != SmsAction.IGNORE
            }

            if (hasRelevantTransaction) {
                val backgroundIntent = HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("homeWidgetExample://sms_received")
                )
                backgroundIntent.send()
            }
        }
    }

    private fun classify(body: String): SmsAction {
        val text = body.lowercase()
        if (matches(text, failed) ||
            matches(text, selfTransfers) ||
            matches(text, creditCardPayments) ||
            matches(text, blockedIpos)
        ) {
            return SmsAction.IGNORE
        }
        if (matches(text, atmWithdrawals)) return SmsAction.ATM_REMINDER
        if (matches(text, fixedDeposits) ||
            matches(text, marketInvestments) ||
            matches(text, walletTopups) ||
            matches(text, loanPayments) ||
            matches(text, bankCharges) ||
            (matches(text, ipoAllotment) && matches(text, debitConfirmation)) ||
            matches(text, retirement) ||
            matches(text, insurance) ||
            matches(text, crypto) ||
            matches(text, governmentPayments) ||
            matches(text, transfersToPeople)
        ) {
            return SmsAction.CATEGORY_CANDIDATE
        }

        val isFinancial = matches(text, financialIndicators)
        val isDebit = matches(text, debitConfirmation)
        return if (isFinancial && isDebit) {
            SmsAction.CATEGORY_CANDIDATE
        } else {
            SmsAction.IGNORE
        }
    }

    private fun matches(text: String, phrases: List<String>): Boolean =
        phrases.any { phrase ->
            val expression = phrase.split(" ").joinToString("\\s+") {
                Regex.escape(it)
            }
            Regex("(?<![a-z0-9])$expression(?![a-z0-9])").containsMatchIn(text)
        }

    private enum class SmsAction {
        IGNORE,
        ATM_REMINDER,
        CATEGORY_CANDIDATE
    }

    private companion object {
        val failed = listOf(
            "failed txn", "txn failed", "transaction declined", "declined",
            "reversal", "amount reversed", "refund", "unsuccessful", "bounced"
        )
        val selfTransfers = listOf(
            "trf to self", "transfer to self", "own a/c", "own account",
            "linked a/c", "neft to self", "imps to own account", "imps to own"
        )
        val creditCardPayments = listOf(
            "cc bill payment", "cc bill", "credit card bill", "cred club",
            "cred", "cheq", "sbi card payment", "hdfc card bill",
            "icici card payment", "axis card payment"
        )
        val blockedIpos = listOf(
            "amount blocked for ipo", "lien marked", "lien created", "asba",
            "amount unblocked", "unallocated", "not allotted"
        )
        val atmWithdrawals = listOf(
            "atm wdl", "atm cash", "cash withdrawal", "nfs", "atm txn",
            "withdrawn at atm"
        )
        val fixedDeposits = listOf(
            "towards td payin", "towards rd drawdown", "td payin",
            "rd drawdown", "fd sweep", "auto sweep to fd", "mod sweep",
            "term deposit", "recurring deposit"
        )
        val marketInvestments = listOf(
            "nse", "bse", "cdsl", "nsdl", "iccl", "indian clearing corp",
            "groww", "zerodha", "upstox", "angel one", "indmoney", "kuvera",
            "coin", "mf utility", "sip", "mutual fund", "sgb",
            "sovereign gold", "digital gold"
        )
        val walletTopups = listOf(
            "paytm wallet", "amazon pay balance", "fastag recharge",
            "fastag", "ncmc", "bmrcl", "metro recharge"
        )
        val loanPayments = listOf(
            "ach dr", "nach", "ecs", "emi", "bajaj finance", "hdfc loan",
            "simpl", "lazypay", "loan repayment"
        )
        val bankCharges = listOf(
            "sms alert charges", "sms alert charge", "amc", "minimum balance",
            "amb charges", "amb charge", "gst", "markup fee",
            "cheque bounce charges", "cheque bounce", "bank charge"
        )
        val ipoAllotment = listOf("ipo allotted", "ipo allotment")
        val debitConfirmation = listOf("debit", "debited", "deducted", "paid")
        val retirement = listOf(
            "ppf contribution", "ppf", "nps contr", "nps", "apy",
            "atal pension", "national pension", "pension contribution", "pli"
        )
        val insurance = listOf(
            "lic premium", "lic", "life insurance", "policy premium",
            "sbi life", "hdfc life", "icici pru", "max life",
            "bajaj allianz", "tata aia", "star health", "health insurance",
            "vehicle insurance", "motor insurance", "home insurance",
            "premium debit"
        )
        val crypto = listOf(
            "coindcx", "coinswitch", "wazirx", "binance",
            "crypto purchase", "crypto", "btc", "eth"
        )
        val governmentPayments = listOf(
            "income tax", "itd", "tin", "gst payment", "challan",
            "municipal tax", "property tax"
        )
        val transfersToPeople = listOf(
            "upi", "imps", "neft", "rtgs", "paid to", "transfer to",
            "fund transfer", "vpa"
        )
        val financialIndicators = listOf(
            "bank", "hdfc", "icici", "axis", "sbi", "kotak", "alert", "txn"
        )
    }
}