import 'package:flutter/material.dart';
import '../../data/models/transaction_model.dart';

class MpesaParser {
  /// Parses a standard raw M-Pesa transaction notification string.
  static TransactionModel? parseNotificationText(String rawText) {
    try {
      // 1. Extract Receipt ID (First 10 alphanumeric characters)
      final RegExp receiptRegex = RegExp(r'^([A-Z0-9]{10})');
      final receiptMatch = receiptRegex.firstMatch(rawText);
      if (receiptMatch == null) return null;
      String id = receiptMatch.group(1)!;

      // 2. Extract numeric money amounts cleanly (The transaction amount)
      final RegExp amountRegex = RegExp(r'(?:KSh|Ksh)\s*([\d,]+\.\d{2})');
      final amountMatch = amountRegex.firstMatch(rawText);
      if (amountMatch == null) return null;
      double amount = double.parse(amountMatch.group(1)!.replaceAll(',', ''));

      // 3. Extract New M-PESA balance if present in the string
      double? realExtractedBalance;
      final RegExp balanceRegex = RegExp(r'balance\s+is\s+(?:KSh|Ksh)\s*([\d,]+\.\d{2})', caseSensitive: false);
      final balanceMatch = balanceRegex.firstMatch(rawText);
      if (balanceMatch != null) {
        realExtractedBalance = double.parse(balanceMatch.group(1)!.replaceAll(',', ''));
      }

      // 4. Determine transaction nature (Deposit vs Withdrawal)
      bool isDeposit = rawText.contains('Received') || rawText.contains('received');

      // 5. Extract Merchant or Person Name cleanly without crashing
      String party = "Unknown Vendor";
      if (isDeposit) {
        final RegExp fromRegex = RegExp(r'from\s+([A-Z\s0-9]+?)(?=\s+on|\d{10})', caseSensitive: false);
        final match = fromRegex.firstMatch(rawText);
        if (match != null) {
          party = match.group(1)!.trim();
        } else if (rawText.contains('from')) {
          String remaining = rawText.split('from')[1].trim();
          party = remaining.length > 25 ? remaining.substring(0, 25).trim() : remaining;
        }
      } else {
        final RegExp toRegex = RegExp(r'sent\s+to\s+([A-Z\s0-9]+?)(?=\s+on|\d{10})', caseSensitive: false);
        final match = toRegex.firstMatch(rawText);
        if (match != null) {
          party = match.group(1)!.trim();
        } else if (rawText.contains('sent to')) {
          String remaining = rawText.split('sent to')[1].trim();
          if (remaining.contains(' on ')) {
            party = remaining.split(' on ')[0].trim();
          } else {
            party = remaining.length > 25 ? remaining.substring(0, 25).trim() : remaining;
          }
        }
      }

      String title = isDeposit ? "Received from $party" : "Sent to $party";

      return TransactionModel(
        id: id,
        title: title,
        time: 'Just Now',
        amount: amount,
        accountType: 'M-Pesa',
        isDeposit: isDeposit,
        realExtractedBalance: realExtractedBalance,
      );
    } catch (e) {
      debugPrint("Parsing exception caught: ${e.toString()}");
      return null;
    }
  }
}
