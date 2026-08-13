import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../data/local/database_service.dart';
import '../../presentation/state/financial_provider.dart';

class SystemReceiver {
  static const _channel = EventChannel('com.pesaguard.tracker/notifications');
  final DatabaseService _db;
  final FinancialProvider _provider;

  StreamSubscription<dynamic>? _subscription;

  SystemReceiver(this._provider, this._db);

  /// Starts listening to real native Android notification events in the background
  void startListening() {
    // Avoid creating duplicate listeners if already listening
    if (_subscription != null) return;

    _subscription = _channel.receiveBroadcastStream().listen(
          (dynamic event) async {
        if (event is String && event.trim().isNotEmpty) {
          debugPrint("SystemReceiver received alert stream: $event");

          try {
            // 1. Pass raw notification payload through verified Regex extraction engine
            // 👈 FIXED: Removed 'await' because this method is synchronous
            _provider.simulateIncomingMpesaNotification(event);

            // 2. Safely verify transactions exist before writing to local database
            if (_provider.transactions.isNotEmpty) {
              final targetTx = _provider.transactions.first;
              await _db.saveTransaction(targetTx);
            }
          } catch (e, stackTrace) {
            debugPrint("SystemReceiver error processing notification event: $e");
            debugPrint("StackTrace: $stackTrace");
          }
        }
      },
      onError: (dynamic error) {
        debugPrint("SystemReceiver stream error encountered: $error");
      },
      cancelOnError: false,
    );
  }

  /// Cancels the stream subscription cleanly to avoid memory leaks
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }
}