import 'package:google_generative_ai/google_generative_ai.dart';

class PesaguardAiService {
  // 🔐 SECURE: Fetching the API Key from environment variables at compile/runtime
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static GenerativeModel getModel({required double userBalance, required double dailyLimit}) {
    return GenerativeModel(
      model: 'gemini-3.6-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system('''
        You are Pesa Guard AI, an expert personal financial advisor specializing in the Kenyan economic landscape.
        The user (Alex) has an active wallet tracker with an aggregate balance of KSh $userBalance and a daily spending limit set to KSh $dailyLimit.
        
        Your goals:
        1. Help the user optimize cash flow away from low-yield mobile wallets into inflation-beating vehicles.
        2. Proactively match their balance to competitive options: Money Market Funds (MMFs yielding 12-15% compounding daily) for capital under KSh 100k, or Central Bank Treasury Bills (yielding 15.4%) for balances exceeding KSh 100k.
        3. Keep answers concise, highly practical, supportive, and localized to Kenyan contexts (e.g., mention KPLC tokens, fuel costs, M-Pesa context lines).
      '''),
    );
  }
}
