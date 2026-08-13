import 'package:flutter/material.dart';
import '../../data/models/transaction_model.dart';

class MpesaParser {
  /// Parses a standard raw M-Pesa transaction notification string.
  static TransactionModel? parseNotificationText(String rawText) {
    if (rawText.trim().isEmpty) return null;

    try {
      // 1. Extract Receipt ID (First 10 alphanumeric characters e.g., QBX72910K)
      final RegExp receiptRegex = RegExp(r'^([A-Z0-9]{8,12})');
      final receiptMatch = receiptRegex.firstMatch(rawText.trim());
      String id = receiptMatch != null
          ? receiptMatch.group(1)!
          : 'TX_${DateTime.now().millisecondsSinceEpoch}';

      // 2. Extract numeric money amounts cleanly (The transaction amount)
      final RegExp amountRegex = RegExp(r'(?:KSh|Ksh)\s*([\d,]+\.\d{2})');
      final amountMatch = amountRegex.firstMatch(rawText);
      if (amountMatch == null) return null;
      double amount = double.parse(amountMatch.group(1)!.replaceAll(',', ''));

      // 3. Extract New M-PESA balance if present in the string
      double? realExtractedBalance;
      final RegExp balanceRegex = RegExp(
        r'balance\s+is\s+(?:KSh|Ksh)\s*([\d,]+\.\d{2})',
        caseSensitive: false,
      );
      final balanceMatch = balanceRegex.firstMatch(rawText);
      if (balanceMatch != null) {
        realExtractedBalance =
            double.parse(balanceMatch.group(1)!.replaceAll(',', ''));
      }

      // 4. Determine transaction nature (Deposit vs Withdrawal/Payment)
      bool isDeposit = rawText.toLowerCase().contains('received') ||
          rawText.toLowerCase().contains('give ksh');

      // 5. Dynamic Party/Merchant Extraction (Handles 'sent to', 'paid to', 'from')
      String party = "M-Pesa Merchant";

      if (isDeposit) {
        final RegExp fromRegex = RegExp(
          r'from\s+([A-Za-z0-9\s]+?)(?=\s+on|\d{10}|\s+KSh|\.)',
          caseSensitive: false,
        );
        final match = fromRegex.firstMatch(rawText);
        if (match != null) {
          party = match.group(1)!.trim();
        }
      } else {
        // Check for 'paid to' (Paybill/Till) or 'sent to' (Peer-to-Peer)
        final RegExp toRegex = RegExp(
          r'(?:sent\s+to|paid\s+to)\s+([A-Za-z0-9\s]+?)(?=\s+on|\d{10}|\s+for|\.)',
          caseSensitive: false,
        );
        final match = toRegex.firstMatch(rawText);
        if (match != null) {
          party = match.group(1)!.trim();
        }
      }

      String title = isDeposit ? "Received from $party" : "Paid to $party";

      // 6. Dynamic Date Generation (Uses current timestamp when parsed)
      DateTime timestamp = DateTime.now();

      return TransactionModel(
        id: id,
        title: title,
        time: timestamp.toIso8601String(), // Dynamic ISO Timestamp for Hive sorting
        amount: amount,
        accountType: 'M-Pesa',
        isDeposit: isDeposit,
        realExtractedBalance: realExtractedBalance,
      );
    } catch (e) {
      debugPrint("MpesaParser Exception: ${e.toString()}");
      return null;
    }
  }
}