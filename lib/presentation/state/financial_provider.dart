import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:hive/hive.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/investment_model.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/category_breakdown.dart';
import '../../core/utils/mpesa_parser.dart';
import '../../core/utils/notification_manager.dart';
import '../../core/utils/pesaguard_ai_service.dart';
import 'dart:convert';

class FinancialProvider extends ChangeNotifier {
  // 1. Core State Variables
  double _mpesaBalance = 0.00;
  double _bankBalance = 0.00;
  double _dailySpendingLimit = 3000.00;
  double _currentDailySpent = 0.00;
  bool _isAiTyping = false;
  String _userName = "";

  // 2. Automated Tracking & Appearance States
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
  List<ChatMessage> _chatMessages = [
    ChatMessage(text: "Hello! I am your Pesa Guard AI. Ask me anything about your current budget trackers or Kenyan investments.", isUser: false),
  ];

  // --- Getters ---
  double get mpesaBalance => _mpesaBalance;
  double get bankBalance => _bankBalance;
  double get totalBalance => _mpesaBalance + _bankBalance;
  double get dailySpendingLimit => _dailySpendingLimit;
  double get currentDailySpent => _currentDailySpent;
  List<TransactionModel> get transactions => _transactions;
  List<ChatMessage> get chatMessages => _chatMessages;
  bool get isAiTyping => _isAiTyping;
  String get userName => _userName.isEmpty ? "User" : _userName;
  bool get isDarkMode => _isDarkMode;
  bool get isMpesaTrackingEnabled => _isMpesaTrackingEnabled;
  bool get isBankTrackingEnabled => _isBankTrackingEnabled;
  String get masterPin => _masterPin;
  bool get isPinLockActive => _isPinLockActive;
  List<InvestmentModel> get aiRecommendations => _aiRecommendations;
  bool get isLoadingRecommendations => _isLoadingRecommendations;

  double get spendingProgressPercentage {
    if (_dailySpendingLimit <= 0) return 0.0;
    double percentage = _currentDailySpent / _dailySpendingLimit;
    return percentage > 1.0 ? 1.0 : percentage;
  }

  // --- Profile & Theme Actions ---
  void loadPersistedProfileName() {
    final box = Hive.box('pesaguard_ledger');
    _userName = box.get('user_profile_name', defaultValue: "") as String;
    if (_userName.isNotEmpty) {
      _chatMessages = [
        ChatMessage(text: "Hello $_userName! I am your Pesa Guard AI. Ask me anything about your current budget trackers or Kenyan investments.", isUser: false),
      ];
    }
    notifyListeners();
  }

  void updateProfileName(String newName) {
    if (newName.trim().isEmpty) return;
    _userName = newName.trim();
    final box = Hive.box('pesaguard_ledger');
    box.put('user_profile_name', _userName);
    _chatMessages = [
      ChatMessage(text: "Hello $_userName! I am your Pesa Guard AI. Ask me anything about your current budget trackers or Kenyan investments.", isUser: false),
    ];
    notifyListeners();
    fetchAiRecommendations();
  }

  void toggleThemeMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  // --- Security & Settings Actions ---
  void updateDailySpendingLimit(double newLimit) {
    if (newLimit <= 0) return;
    _dailySpendingLimit = newLimit;
    notifyListeners();
  }

  void updateMasterPin(String newPin) {
    if (newPin.length == 4 && double.tryParse(newPin) != null) {
      _masterPin = newPin;
      notifyListeners();
    }
  }

  void toggleMpesaTracking(bool value) {
    _isMpesaTrackingEnabled = value;
    notifyListeners();
  }

  void toggleBankTracking(bool value) {
    _isBankTrackingEnabled = value;
    notifyListeners();
  }

  // --- Transaction & Data Actions ---
  void addAutomatedTransaction(TransactionModel newTx) {
    _transactions.insert(0, newTx);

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

    if (!newTx.isDeposit) {
      double oldSpent = _currentDailySpent;
      _currentDailySpent += newTx.amount;
      if (_currentDailySpent > _dailySpendingLimit && oldSpent <= _dailySpendingLimit) {
        NotificationManager.showOverspendingAlert(spent: _currentDailySpent, limit: _dailySpendingLimit);
      }
    }
    notifyListeners();
    fetchAiRecommendations();
  }

  void simulateIncomingMpesaNotification(String rawNotificationText) {
    TransactionModel? parsedTx = MpesaParser.parseNotificationText(rawNotificationText);
    if (parsedTx != null) {
      addAutomatedTransaction(parsedTx);
    }
  }

  Future<void> clearAllLocalLedgerData() async {
    final box = Hive.box('pesaguard_ledger');
    await box.clear();
    _mpesaBalance = 0.00;
    _bankBalance = 0.00;
    _currentDailySpent = 0.00;
    _userName = "";
    _transactions.clear();
    _aiRecommendations = [];
    _chatMessages = [
      ChatMessage(text: "Hello! I am your Pesa Guard AI. Ask me anything about your current budget trackers or Kenyan investments.", isUser: false),
    ];
    notifyListeners();
  }

  // --- Truly Dynamic AI Actions ---

  Future<void> fetchAiRecommendations() async {
    if (totalBalance <= 0 && _transactions.isEmpty) return;
    
    _isLoadingRecommendations = true;
    notifyListeners();

    try {
      final jsonResponse = await PesaguardAiService.getStructuredInvestmentAdvice(
        userBalance: totalBalance,
        recentTransactions: _transactions.map((t) => t.title).toList(),
      );

      if (jsonResponse != null) {
        final List<dynamic> decoded = jsonDecode(jsonResponse);
        _aiRecommendations = decoded.map((item) => InvestmentModel.fromJson(item as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint("Failed to fetch AI tips: $e");
      _aiRecommendations = getStaticRecommendations();
    } finally {
      _isLoadingRecommendations = false;
      notifyListeners();
    }
  }

  List<InvestmentModel> getStaticRecommendations() {
    double currentBalance = totalBalance;
    if (currentBalance < 10000) {
      return [InvestmentModel(
          title: "Emergency Cushion Pool",
          whyText: "Prioritise liquidity.",
          actionText: "Lock KSh 3,000 in mobile wallet pockets.",
          expectedYield: "8-10%")];
    } else {
      return [InvestmentModel(
          title: "Money Market Funds (MMFs)",
          whyText: "Beats local inflation leaks.",
          actionText: "Allocate KSh ${(currentBalance * 0.4).toInt()} into a regulated local MMF.",
          expectedYield: "12-15%")];
    }
  }

  Future<void> askPesaguardAi(String userPrompt) async {
    if (userPrompt.trim().isEmpty) return;
    _chatMessages.add(ChatMessage(text: userPrompt, isUser: true));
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
        _chatMessages.add(ChatMessage(text: "No response text received from AI engine.", isUser: false));
      }
    } catch (e) {
      debugPrint("AI Service exception caught: $e");
      _chatMessages.add(ChatMessage(text: "Service error. Please verify your connection or try again shortly.", isUser: false));
    } finally {
      _isAiTyping = false;
      notifyListeners();
    }
  }

  List<CategoryBreakdown> getCategorySpending() {
    double foodTotal = 0.0;
    double utilityTotal = 0.0;
    double transfersTotal = 0.0;

    for (var tx in _transactions) {
      if (!tx.isDeposit) {
        String titleLower = tx.title.toLowerCase();
        if (titleLower.contains('naivas') || titleLower.contains('carrefour') || titleLower.contains('quickmart') || titleLower.contains('food') || titleLower.contains('kfc') || titleLower.contains('java')) {
          foodTotal += tx.amount;
        } else if (titleLower.contains('kplc') || titleLower.contains('token') || titleLower.contains('safaricom') || titleLower.contains('fibre') || titleLower.contains('zuku') || titleLower.contains('bill')) {
          utilityTotal += tx.amount;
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
        categoryName: "Other Peer Transfers",
        amount: transfersTotal,
        displayColor: Colors.purpleAccent,
        icon: Icons.swap_horiz,
      ),
    ];
  }
}
