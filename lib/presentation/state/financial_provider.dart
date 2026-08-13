import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:hive/hive.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/investment_model.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/category_breakdown.dart';
import '../../data/local/database_service.dart';
import '../../core/utils/mpesa_parser.dart';
import '../../core/utils/notification_manager.dart';
import '../../core/utils/pesaguard_ai_service.dart';

class FinancialProvider extends ChangeNotifier {
  static const String _boxName = 'pesaguard_ledger';
  final DatabaseService _db = DatabaseService();

  // 1. Core State Variables
  double _mpesaBalance = 0.00;
  double _bankBalance = 0.00;
  double _dailySpendingLimit = 3000.00;
  double _currentDailySpent = 0.00;
  DateTime _lastSpendResetDate = DateTime.now();
  bool _isAiTyping = false;
  String _userName = "";

  // 2. Automated Tracking & Security Settings
  bool _isMpesaTrackingEnabled = true;
  bool _isBankTrackingEnabled = true;
  bool _isDarkMode = true;
  String _masterPin = "1234";
  bool _isPinLockActive = true;

  // 3. Dynamic Recommendations State
  List<InvestmentModel> _aiRecommendations = [];
  bool _isLoadingRecommendations = false;

  // 4. Data Lists
  final List<TransactionModel> _transactions = [];
  List<ChatMessage> _chatMessages = [];

  // --- Initializer ---
  Future<void> initializeProvider() async {
    final box = Hive.box(_boxName);

    // Restore profile settings
    _userName = box.get('user_profile_name', defaultValue: "") as String;
    _dailySpendingLimit = (box.get('daily_spending_limit', defaultValue: 3000.00) as num).toDouble();
    _isMpesaTrackingEnabled = box.get('is_mpesa_tracking', defaultValue: true) as bool;
    _isBankTrackingEnabled = box.get('is_bank_tracking', defaultValue: true) as bool;
    _isDarkMode = box.get('is_dark_mode', defaultValue: true) as bool;
    _masterPin = box.get('master_pin', defaultValue: "1234") as String;
    _isPinLockActive = box.get('is_pin_lock_active', defaultValue: true) as bool;

    // Restore Chat Messages
    final rawChat = box.get('chat_history', defaultValue: []);
    if (rawChat is List && rawChat.isNotEmpty) {
      _chatMessages = rawChat
          .map((item) => ChatMessage.fromMap(Map<dynamic, dynamic>.from(item as Map)))
          .toList();
    } else {
      _resetDefaultChatMessage();
    }

    // Restore Transactions from Hive
    final savedTx = _db.getAllTransactions();
    _transactions.clear();
    for (var tx in savedTx) {
      addAutomatedTransaction(tx, isHistorical: true);
    }

    notifyListeners();
    fetchAiRecommendations();
  }

  void _resetDefaultChatMessage() {
    final greeting = _userName.isNotEmpty
        ? "Hello $_userName! I am your Pesa Guard AI. Ask me anything about your current budget trackers or Kenyan investments."
        : "Hello! I am your Pesa Guard AI. Ask me anything about your current budget trackers or Kenyan investments.";
    _chatMessages = [ChatMessage(text: greeting, isUser: false)];
  }

  // --- Getters ---
  double get mpesaBalance => _mpesaBalance;
  double get bankBalance => _bankBalance;
  double get totalBalance => _mpesaBalance + _bankBalance;
  double get dailySpendingLimit => _dailySpendingLimit;
  double get currentDailySpent => _currentDailySpent;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  bool get isAiTyping => _isAiTyping;
  String get userName => _userName.isEmpty ? "User" : _userName;
  bool get isDarkMode => _isDarkMode;
  bool get isMpesaTrackingEnabled => _isMpesaTrackingEnabled;
  bool get isBankTrackingEnabled => _isBankTrackingEnabled;
  String get masterPin => _masterPin;
  bool get isPinLockActive => _isPinLockActive;
  List<InvestmentModel> get aiRecommendations => List.unmodifiable(_aiRecommendations);
  bool get isLoadingRecommendations => _isLoadingRecommendations;

  double get spendingProgressPercentage {
    if (_dailySpendingLimit <= 0) return 0.0;
    double percentage = _currentDailySpent / _dailySpendingLimit;
    return percentage > 1.0 ? 1.0 : percentage;
  }

  // --- Profile & Preferences ---
  void updateProfileName(String newName) {
    if (newName.trim().isEmpty) return;
    _userName = newName.trim();
    final box = Hive.box(_boxName);
    box.put('user_profile_name', _userName);
    _resetDefaultChatMessage();
    notifyListeners();
    fetchAiRecommendations();
  }

  void toggleThemeMode(bool value) {
    _isDarkMode = value;
    final box = Hive.box(_boxName);
    box.put('is_dark_mode', _isDarkMode);
    notifyListeners();
  }

  // --- Security & Limit Settings ---
  void updateDailySpendingLimit(double newLimit) {
    if (newLimit <= 0) return;
    _dailySpendingLimit = newLimit;
    final box = Hive.box(_boxName);
    box.put('daily_spending_limit', _dailySpendingLimit);
    notifyListeners();
  }

  void updateMasterPin(String newPin) {
    if (newPin.length == 4 && double.tryParse(newPin) != null) {
      _masterPin = newPin;
      final box = Hive.box(_boxName);
      box.put('master_pin', _masterPin);
      notifyListeners();
    }
  }

  void togglePinLock(bool value) {
    _isPinLockActive = value;
    final box = Hive.box(_boxName);
    box.put('is_pin_lock_active', _isPinLockActive);
    notifyListeners();
  }

  void toggleMpesaTracking(bool value) {
    _isMpesaTrackingEnabled = value;
    final box = Hive.box(_boxName);
    box.put('is_mpesa_tracking', _isMpesaTrackingEnabled);
    notifyListeners();
  }

  void toggleBankTracking(bool value) {
    _isBankTrackingEnabled = value;
    final box = Hive.box(_boxName);
    box.put('is_bank_tracking', _isBankTrackingEnabled);
    notifyListeners();
  }

  // --- Transaction Actions ---
  void addAutomatedTransaction(TransactionModel newTx, {bool isHistorical = false}) {
    // 1. Prevent duplicate logs by ID
    if (!isHistorical && _transactions.any((tx) => tx.id == newTx.id)) return;

    // 2. Check if day changed to reset daily spent metric
    _checkAndResetDailySpent();

    _transactions.insert(0, newTx);

    // 3. Balance Calculations
    if (newTx.realExtractedBalance != null) {
      if (newTx.accountType == 'M-Pesa') {
        _mpesaBalance = newTx.realExtractedBalance!;
      } else {
        _bankBalance = newTx.realExtractedBalance!;
      }
    } else {
      if (newTx.accountType == 'M-Pesa') {
        _mpesaBalance += newTx.isDeposit ? newTx.amount : -newTx.amount;
      } else {
        _bankBalance += newTx.isDeposit ? newTx.amount : -newTx.amount;
      }
    }

    // 4. Daily Spend Limit Tracking
    if (!newTx.isDeposit) {
      double oldSpent = _currentDailySpent;
      _currentDailySpent += newTx.amount;

      if (!isHistorical &&
          _currentDailySpent > _dailySpendingLimit &&
          oldSpent <= _dailySpendingLimit) {
        NotificationManager.showOverspendingAlert(
          spent: _currentDailySpent,
          limit: _dailySpendingLimit,
        );
      }
    }

    notifyListeners();

    if (!isHistorical) {
      fetchAiRecommendations();
    }
  }

  void simulateIncomingMpesaNotification(String rawNotificationText) {
    if (!_isMpesaTrackingEnabled) return;
    TransactionModel? parsedTx = MpesaParser.parseNotificationText(rawNotificationText);
    if (parsedTx != null) {
      addAutomatedTransaction(parsedTx);
    }
  }

  void _checkAndResetDailySpent() {
    final now = DateTime.now();
    if (now.day != _lastSpendResetDate.day ||
        now.month != _lastSpendResetDate.month ||
        now.year != _lastSpendResetDate.year) {
      _currentDailySpent = 0.0;
      _lastSpendResetDate = now;
    }
  }

  Future<void> clearAllLocalLedgerData() async {
    await _db.clearAllTransactions();
    final box = Hive.box(_boxName);
    await box.clear();

    _mpesaBalance = 0.00;
    _bankBalance = 0.00;
    _currentDailySpent = 0.00;
    _userName = "";
    _transactions.clear();
    _aiRecommendations = [];
    _resetDefaultChatMessage();

    notifyListeners();
  }

  // --- Dynamic AI Actions ---
  Future<void> fetchAiRecommendations() async {
    if (totalBalance <= 0 && _transactions.isEmpty) return;

    _isLoadingRecommendations = true;
    notifyListeners();

    try {
      final jsonResponse = await PesaguardAiService.getStructuredInvestmentAdvice(
        userBalance: totalBalance,
        recentTransactions: _transactions.take(10).map((t) => t.title).toList(),
      );

      if (jsonResponse != null) {
        final List<dynamic> decoded = jsonDecode(jsonResponse);
        _aiRecommendations = decoded
            .map((item) => InvestmentModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        _aiRecommendations = getStaticRecommendations();
      }
    } catch (e) {
      debugPrint("Failed to fetch dynamic AI recommendations: $e");
      _aiRecommendations = getStaticRecommendations();
    } finally {
      _isLoadingRecommendations = false;
      notifyListeners();
    }
  }

  List<InvestmentModel> getStaticRecommendations() {
    double currentBalance = totalBalance;
    if (currentBalance < 10000) {
      return [
        InvestmentModel(
          title: "Emergency Cushion Pool",
          whyText: "Prioritise high-liquidity capital retention.",
          actionText: "Lock KSh 3,000 into high-yield mobile wallet pockets.",
          expectedYield: "8-10%",
        )
      ];
    } else {
      return [
        InvestmentModel(
          title: "Money Market Funds (MMFs)",
          whyText: "Protects liquid wealth from inflation leaks.",
          actionText: "Allocate KSh ${(currentBalance * 0.4).toInt()} into a regulated local MMF.",
          expectedYield: "12-15%",
        )
      ];
    }
  }

  Future<void> askPesaguardAi(String userPrompt) async {
    if (userPrompt.trim().isEmpty) return;

    _chatMessages.add(ChatMessage(text: userPrompt.trim(), isUser: true));
    _isAiTyping = true;
    notifyListeners();

    try {
      final model = PesaguardAiService.getModel(
        userBalance: totalBalance,
        dailyLimit: _dailySpendingLimit,
      );
      final response = await model.generateContent([Content.text(userPrompt)]);
      final replyText = response.text;

      if (replyText != null && replyText.isNotEmpty) {
        _chatMessages.add(ChatMessage(text: replyText.trim(), isUser: false));
      } else {
        _chatMessages.add(
          ChatMessage(text: "No dynamic analysis generated. Please check query formatting.", isUser: false),
        );
      }

      // Persist Chat History locally
      _saveChatHistory();
    } catch (e) {
      debugPrint("AI Service Exception: $e");
      _chatMessages.add(
        ChatMessage(
          text: "Service error. Please verify network connectivity and API keys.",
          isUser: false,
        ),
      );
    } finally {
      _isAiTyping = false;
      notifyListeners();
    }
  }

  void _saveChatHistory() {
    try {
      final box = Hive.box(_boxName);
      final chatData = _chatMessages.map((m) => m.toMap()).toList();
      box.put('chat_history', chatData);
    } catch (e) {
      debugPrint("Error persisting chat history: $e");
    }
  }

  // --- Category Breakdown Engine ---
  List<CategoryBreakdown> getCategorySpending() {
    double foodTotal = 0.0;
    double utilityTotal = 0.0;
    double transportTotal = 0.0;
    double transfersTotal = 0.0;

    for (var tx in _transactions) {
      if (!tx.isDeposit) {
        String titleLower = tx.title.toLowerCase();

        if (titleLower.contains('naivas') ||
            titleLower.contains('carrefour') ||
            titleLower.contains('quickmart') ||
            titleLower.contains('chandarana') ||
            titleLower.contains('supermarket') ||
            titleLower.contains('food') ||
            titleLower.contains('kfc') ||
            titleLower.contains('java') ||
            titleLower.contains('restaurant')) {
          foodTotal += tx.amount;
        } else if (titleLower.contains('kplc') ||
            titleLower.contains('token') ||
            titleLower.contains('safaricom') ||
            titleLower.contains('fibre') ||
            titleLower.contains('zuku') ||
            titleLower.contains('water') ||
            titleLower.contains('bill')) {
          utilityTotal += tx.amount;
        } else if (titleLower.contains('rubis') ||
            titleLower.contains('shell') ||
            titleLower.contains('total') ||
            titleLower.contains('uber') ||
            titleLower.contains('bolt') ||
            titleLower.contains('matatu') ||
            titleLower.contains('fare')) {
          transportTotal += tx.amount;
        } else {
          transfersTotal += tx.amount;
        }
      }
    }

    return [
      CategoryBreakdown(
        categoryName: "Groceries & Food",
        amount: foodTotal,
        displayColor: Colors.amber,
        icon: Icons.shopping_basket,
      ),
      CategoryBreakdown(
        categoryName: "Utilities & Bills",
        amount: utilityTotal,
        displayColor: Colors.blueAccent,
        icon: Icons.electric_bolt,
      ),
      CategoryBreakdown(
        categoryName: "Transport & Fuel",
        amount: transportTotal,
        displayColor: Colors.orangeAccent,
        icon: Icons.directions_car,
      ),
      CategoryBreakdown(
        categoryName: "Peer Transfers & Others",
        amount: transfersTotal,
        displayColor: Colors.purpleAccent,
        icon: Icons.swap_horiz,
      ),
    ];
  }
}