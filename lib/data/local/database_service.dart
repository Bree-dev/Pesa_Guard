import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';

class DatabaseService {
  static const String _boxName = 'pesaguard_ledger';

  /// Initializes Hive flutter bindings and opens the persistent ledger box
  Future<void> init() async {
    try {
      await Hive.initFlutter();
      await Hive.openBox(_boxName);
    } catch (e) {
      debugPrint("DatabaseService Initialization Error: $e");
    }
  }

  /// Fetches all transactions from local storage safely
  List<TransactionModel> getAllTransactions() {
    try {
      final box = Hive.box(_boxName);

      // Filter only Map entries to avoid casting errors if settings are stored in the same box
      final transactions = <TransactionModel>[];

      for (var key in box.keys) {
        final item = box.get(key);
        if (item is Map) {
          try {
            final txMap = Map<dynamic, dynamic>.from(item);
            transactions.add(TransactionModel.fromMap(txMap));
          } catch (e) {
            debugPrint("Failed to parse transaction at key $key: $e");
          }
        }
      }

      // Return newest transactions first
      return transactions.reversed.toList();
    } catch (e) {
      debugPrint("Error fetching transactions: $e");
      return [];
    }
  }

  /// Stores a transaction record permanently in local memory
  Future<void> saveTransaction(TransactionModel transaction) async {
    try {
      final box = Hive.box(_boxName);
      await box.add(transaction.toMap());
    } catch (e) {
      debugPrint("Error saving transaction: $e");
    }
  }

  /// Deletes a transaction by its Hive storage key or index
  Future<void> deleteTransactionAt(int index) async {
    try {
      final box = Hive.box(_boxName);
      await box.deleteAt(index);
    } catch (e) {
      debugPrint("Error deleting transaction at index $index: $e");
    }
  }

  /// Clears all transaction history from local storage
  Future<void> clearAllTransactions() async {
    try {
      final box = Hive.box(_boxName);
      await box.clear();
    } catch (e) {
      debugPrint("Error clearing ledger box: $e");
    }
  }

  /// Saves generic app settings or metadata (e.g. daily spending limits, balance caches)
  Future<void> saveSetting(String key, dynamic value) async {
    try {
      final box = Hive.box(_boxName);
      await box.put('setting_$key', value);
    } catch (e) {
      debugPrint("Error saving setting $key: $e");
    }
  }

  /// Retrieves a saved setting or metadata value
  dynamic getSetting(String key, {dynamic defaultValue}) {
    try {
      final box = Hive.box(_boxName);
      return box.get('setting_$key', defaultValue: defaultValue);
    } catch (e) {
      debugPrint("Error fetching setting $key: $e");
      return defaultValue;
    }
  }
}