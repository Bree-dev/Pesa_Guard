import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';

class DatabaseService {
  static const String _boxName = 'pesaguard_ledger';

  // Open the local storage files on the phone display
  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  // Fetch all transactions from local phone memory logs
  List<TransactionModel> getAllTransactions() {
    final box = Hive.box(_boxName);
    return box.values.map((item) => TransactionModel.fromMap(Map<dynamic, dynamic>.from(item))).toList().reversed.toList();
  }

  // Store a transaction record permanently
  Future<void> saveTransaction(TransactionModel transaction) async {
    final box = Hive.box(_boxName);
    await box.add(transaction.toMap());
  }
}
