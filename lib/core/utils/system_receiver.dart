import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../../data/local/database_service.dart';
import '../../presentation/state/financial_provider.dart';

class SystemReceiver {
  static const _channel = EventChannel('com.pesaguard.tracker/notifications');
  final DatabaseService _db = DatabaseService();
  final FinancialProvider _provider;

  SystemReceiver(this._provider);

  /// Starts listening to real native Android notification events in the background
  void startListening() {
    _channel.receiveBroadcastStream().listen((dynamic event) async {
      if (event is String) {
        debugPrint("SystemReceiver received alert stream: $event");

        // 1. Pass raw message through our verified Regex extraction engine
        _provider.simulateIncomingMpesaNotification(event);

        // 2. Fetch the latest parsed item from state and write it permanently to Hive
        if (_provider.transactions.isNotEmpty) {
          final targetTx = _provider.transactions.first;
          await _db.saveTransaction(targetTx);
        }
      }
    }, onError: (error) {
      debugPrint("SystemReceiver stream error encountered: $error");
    });
  }
}
