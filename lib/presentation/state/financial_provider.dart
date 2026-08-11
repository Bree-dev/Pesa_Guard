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

class FinancialProvider extends ChangeNotifier {
  double _mpesaBalance = 24500.00;
  double _bankBalance = 50000.00;
  double _dailySpendingLimit = 3000.00;
  double _currentDailySpent = 2100.00;
  bool _isAiTyping = false;
  bool _isDarkMode = true; // Default theme is our premium sapphire dark profile

  final List<TransactionModel> _transactions = [
    TransactionModel(id: '1',
        title: 'Sent to John Doe (M-Pesa)',
        time: '09:14 AM',
        amount: 1200.00,
        accountType: 'M-Pesa',
        isDeposit: false),
    TransactionModel(id: '2',
        title: 'Salary Deposit (Equity)',
        time: 'Yesterday',
        amount: 45000.00,
        accountType: 'Bank',
        isDeposit: true),
    TransactionModel(id: '3',
        title: 'KPLC Electricity Bill (Bank)',
        time: '2 Days Ago',
        amount: 3500.00,
        accountType: 'Bank',
        isDeposit: false),
  ];

  final List<ChatMessage> _chatMessages = [
    ChatMessage(
        text: "Hello Alex! I am your Pesa Guard AI. Ask me anything about your current budget trackers or Kenyan investments.",
        isUser: false),
  ];

  // Getters
  double get mpesaBalance => _mpesaBalance;

  double get bankBalance => _bankBalance;

  double get totalBalance => _mpesaBalance + _bankBalance;

  double get dailySpendingLimit => _dailySpendingLimit;

  double get currentDailySpent => _currentDailySpent;

  List<TransactionModel> get transactions => _transactions;

  List<ChatMessage> get chatMessages => _chatMessages;

  bool get isAiTyping => _isAiTyping;

  double get spendingProgressPercentage {
    if (_dailySpendingLimit == 0) return 0.0;
    return _currentDailySpent / _dailySpendingLimit;
  }
  bool get isDarkMode => _isDarkMode;
  void toggleThemeMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void addAutomatedTransaction(TransactionModel newTx) {
    _transactions.insert(0, newTx);
    if (newTx.accountType == 'M-Pesa') {
      _mpesaBalance += newTx.isDeposit ? newTx.amount : -newTx.amount;
    } else {
      _bankBalance += newTx.isDeposit ? newTx.amount : -newTx.amount;
    }
    if (!newTx.isDeposit) {
      double oldSpent = _currentDailySpent;
      _currentDailySpent += newTx.amount;
      if (_currentDailySpent > _dailySpendingLimit &&
          oldSpent <= _dailySpendingLimit) {
        NotificationManager.showOverspendingAlert(
            spent: _currentDailySpent, limit: _dailySpendingLimit);
      }
    }
    notifyListeners();
  }

  void simulateIncomingMpesaNotification(String rawNotificationText) {
    TransactionModel? parsedTx = MpesaParser.parseNotificationText(
        rawNotificationText);
    if (parsedTx != null) addAutomatedTransaction(parsedTx);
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

      final content = [Content.text(userPrompt)];
      final response = await model.generateContent(content);
      
      final replyText = response.text;
      if (replyText != null && replyText.isNotEmpty) {
        _chatMessages.add(ChatMessage(text: replyText.trim(), isUser: false));
      } else {
        _chatMessages.add(ChatMessage(text: "No response text received from AI engine.", isUser: false));
      }
    } catch (e) {
      debugPrint("AI Service exception caught: $e");
      _chatMessages.add(ChatMessage(
          text: "Service error. Please verify your connection or try again shortly.",
          isUser: false
      ));
    } finally {
      _isAiTyping = false;
      notifyListeners();
    }
  }


  List<InvestmentModel> getAIRecommendations() {
      double currentBalance = totalBalance;
      List<InvestmentModel> recommendations = [];
      if (currentBalance < 10000) {
        recommendations.add(InvestmentModel(title: "Emergency Cushion Pool",
            whyText: "Prioritise liquidity.",
            actionText: "Lock KSh 3,000 in mobile wallet pockets.",
            expectedYield: "8-10%"));
      } else {
        recommendations.add(InvestmentModel(title: "Money Market Funds (MMFs)",
            whyText: "Beats local inflation leaks.",
            actionText: "Allocate KSh ${(currentBalance * 0.4)
                .toInt()} into a regulated local MMF.",
            expectedYield: "12-15%"));
      }
      return recommendations;
    }

  // 👈 ADD THIS METHOD INSIDE THE BOTTOM OF YOUR FINANCIAL PROVIDER CLASS

  List<CategoryBreakdown> getCategorySpending() {
    double foodTotal = 0.0;
    double utilityTotal = 0.0;
    double transfersTotal = 0.0;

    // Loop through your live ledger histories to accumulate totals by keyword matching
    for (var tx in _transactions) {
      if (!tx.isDeposit) { // Track expenses only
        String titleLower = tx.title.toLowerCase();

        if (titleLower.contains('naivas') || titleLower.contains('carrefour') || titleLower.contains('food')) {
          foodTotal += tx.amount;
        } else if (titleLower.contains('kplc') || titleLower.contains('safaricom') || titleLower.contains('fibre') || titleLower.contains('bill')) {
          utilityTotal += tx.amount;
        } else {
          transfersTotal += tx.amount;
        }
      }
    }

    return [
      CategoryBreakdown(
        categoryName: "Groceries & Food (Naivas / Carrefour)",
        amount: foodTotal == 0.0 ? 1500.0 : foodTotal, // Seeding your mock simulator vector default values
        displayColor: Colors.amber,
        icon: Icons.shopping_basket,
      ),
      CategoryBreakdown(
        categoryName: "Utilities & Bills (KPLC / Fibre)",
        amount: utilityTotal == 0.0 ? 3500.0 : utilityTotal,
        displayColor: Colors.blueAccent,
        icon: Icons.electric_bolt,
      ),
      CategoryBreakdown(
        categoryName: "Other Peer Transfers (M-Pesa / Bank)",
        amount: transfersTotal == 0.0 ? 1200.0 : transfersTotal,
        displayColor: Colors.purpleAccent,
        icon: Icons.swap_horiz,
      ),
    ];
  }

  bool _isMpesaTrackingEnabled = true;
  bool _isBankTrackingEnabled = true;

  bool get isMpesaTrackingEnabled => _isMpesaTrackingEnabled;
  bool get isBankTrackingEnabled => _isBankTrackingEnabled;

  /// Dynamically updates the daily cap threshold value from user inputs
  void updateDailySpendingLimit(double newLimit) {
    if (newLimit <= 0) return;
    _dailySpendingLimit = newLimit;
    notifyListeners(); // Forces the main screen progress bars to update instantly
  }

  /// Toggles the background M-Pesa automation stream receiver channel
  void toggleMpesaTracking(bool value) {
    _isMpesaTrackingEnabled = value;
    notifyListeners();
  }

  /// Toggles the background Bank automation stream receiver channel
  void toggleBankTracking(bool value) {
    _isBankTrackingEnabled = value;
    notifyListeners();
  }
  Future<void> clearAllLocalLedgerData() async {
    // 1. Wipe out any cached items stored inside the local Hive file container box
    final box = Hive.box('pesaguard_ledger');
    await box.clear();

    // 2. Reset running transactional wallet balance indicators back to default baselines
    _mpesaBalance = 24500.00;
    _bankBalance = 50000.00;
    _currentDailySpent = 2100.00;
    _dailySpendingLimit = 3000.00;

    // 3. Clear our reactive history timeline transaction array list
    _transactions.clear();

    // 4. Repopulate starting mock tracker rows so the layout view isn't completely empty
    _transactions.addAll([
      TransactionModel(id: '1', title: 'Sent to John Doe (M-Pesa)', time: '09:14 AM', amount: 1200.00, accountType: 'M-Pesa', isDeposit: false),
      TransactionModel(id: '2', title: 'Salary Deposit (Equity)', time: 'Yesterday', amount: 45000.00, accountType: 'Bank', isDeposit: true),
      TransactionModel(id: '3', title: 'KPLC Electricity Bill (Bank)', time: '2 Days Ago', amount: 3500.00, accountType: 'Bank', isDeposit: false),
    ]);

    notifyListeners(); // Forces all active dashboard layouts across all tabs to reset visually
  }

  //  THESE PIN VARIABLES AND METHODS INSIDE YOUR FINANCIAL PROVIDER CLASS

  String _masterPin = "1234"; // Default fallback testing passcode PIN
  bool _isPinLockActive = true;

  String get masterPin => _masterPin;
  bool get isPinLockActive => _isPinLockActive;

  /// Changes the application master PIN securely from settings input fields
  void updateMasterPin(String newPin) {
    if (newPin.length == 4 && double.tryParse(newPin) != null) {
      _masterPin = newPin;
      notifyListeners();
    }
  }


}
