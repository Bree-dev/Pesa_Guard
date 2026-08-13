import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class PesaguardAiService {
  // Reads GEMINI_API_KEY injected via secret.json / --dart-define-from-file
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static String get apiKey {
    if (_apiKey.isEmpty) {
      debugPrint(
        "⚠️ WARNING: GEMINI_API_KEY is empty. Ensure secret.json is loaded via --dart-define-from-file=secret.json",
      );
    }
    return _apiKey;
  }

  /// Dynamic Model Generator with customized system instructions
  static GenerativeModel getModel({
    required double userBalance,
    required double dailyLimit,
    String userName = "User",
  }) {
    return GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
      systemInstruction: Content.system('''
        You are Pesa Guard AI, an expert personal financial advisor specializing in the Kenyan economic landscape.
        The user ($userName) has an active wallet tracker with an aggregate balance of KSh ${userBalance.toStringAsFixed(2)} and a daily spending limit set to KSh ${dailyLimit.toStringAsFixed(2)}.
        
        Your goals:
        1. Help the user optimize cash flow away from low-yield mobile wallets into inflation-beating vehicles.
        2. Proactively match their balance to competitive options: Money Market Funds (MMFs yielding 12-15% compounding daily) for capital under KSh 100k, or Treasury Bills for balances exceeding KSh 100k.
        3. Keep answers concise, highly practical, supportive, and localized to Kenyan contexts (e.g., mention KPLC tokens, fuel costs, M-Pesa context lines).
      '''),
    );
  }

  /// Fetches personalized investment cards in strict JSON format dynamically
  static Future<String?> getStructuredInvestmentAdvice({
    required double userBalance,
    required List<String> recentTransactions,
    String userName = "User",
  }) async {
    if (apiKey.isEmpty) {
      debugPrint("Execution skipped: GEMINI_API_KEY is not defined.");
      return null;
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
        ),
        systemInstruction: Content.system('''
          You are a Kenyan investment bot advising $userName. Analyze the user's balance and transaction history.
          Return exactly 2 personalized investment recommendations for the Kenyan market.
          
          Output MUST be a JSON array of objects with these exact keys:
          - "title": Name of the fund or vehicle (e.g., "Zimele MMF", "Equity Money Market")
          - "whyText": One short sentence on why this fits their current balance of KSh ${userBalance.toStringAsFixed(0)}.
          - "actionText": One specific action (e.g., "Transfer KSh 5,000 to X").
          - "expectedYield": The current annual percentage (e.g., "14.5%").
        '''),
      );

      final String prompt =
          "User Balance: KSh ${userBalance.toStringAsFixed(2)}. Recent Activity: ${recentTransactions.take(5).join(', ')}";
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text;
    } catch (e) {
      debugPrint("PesaguardAiService Exception: $e");
      return null;
    }
  }
}