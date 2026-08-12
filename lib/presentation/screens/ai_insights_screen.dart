import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../state/financial_provider.dart';

class AiInsightsScreen extends StatefulWidget {
  const AiInsightsScreen({super.key});

  @override
  State<AiInsightsScreen> createState() => _AiInsightsScreenState();
}

class _AiInsightsScreenState extends State<AiInsightsScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 🌗 Determine the active brightness profile cleanly
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic color maps that adapt beautifully to Light or Dark configurations
    final Color surfaceColor = isDark ? const Color(0xFF111E35) : Colors.white;
    final Color headerCardBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFEDF2F7);
    final Color inputFieldBg = isDark ? const Color(0xFF111E35) : const Color(0xFFF1F5F9);
    final Color textPrimaryColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color textSecondaryColor = isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        final messages = provider.chatMessages;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Tracks global theme background
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'AI Financial Advisory',
                    style: TextStyle(
                        color: textPrimaryColor, // Flips between black/white text automatically
                        fontSize: 22,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                ),

                // Live Parameter Header Tag
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: headerCardBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "📊 Wallet Pool: KSh ${provider.totalBalance.toInt()} | Active Spending Cap: KSh ${provider.dailySpendingLimit.toInt()}",
                      style: TextStyle(
                          color: textSecondaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Scrollable Chat Message Area Array
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      return Align(
                        alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(14),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            // User bubble stays vibrant blue, AI bubble toggles surface backgrounds cleanly
                            color: msg.isUser ? const Color(0xFF1E75FF) : surfaceColor,
                            borderRadius: BorderRadius.circular(12).copyWith(
                              bottomLeft: msg.isUser ? const Radius.circular(12) : const Radius.circular(0),
                              bottomRight: msg.isUser ? const Radius.circular(0) : const Radius.circular(12),
                            ),
                            boxShadow: !isDark && !msg.isUser
                                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))]
                                : null,
                          ),
                          child: Text(
                            msg.text,
                            softWrap: true,
                            style: TextStyle(
                              // User text stays white, AI text responds dynamically to light/dark rules
                              color: msg.isUser ? Colors.white : textPrimaryColor,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                if (provider.isAiTyping)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4),
                    child: Text(
                        "Pesa Guard AI is analyzing...",
                        style: TextStyle(color: textSecondaryColor, fontSize: 11, fontStyle: FontStyle.italic)
                    ),
                  ),

                // Interactive Bottom Dialogue Input Controller Node
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                        color: inputFieldBg,
                        borderRadius: BorderRadius.circular(12)
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _textController,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            style: TextStyle(color: textPrimaryColor, fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Ask your advisor anything...',
                              hintStyle: TextStyle(color: textSecondaryColor),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send, color: Color(0xFF1E75FF), size: 20),
                          onPressed: () {
                            if (_textController.text.trim().isNotEmpty) {
                              provider.askPesaguardAi(_textController.text);
                              _textController.clear();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
