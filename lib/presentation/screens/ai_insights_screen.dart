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
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _handleSendPrompt(FinancialProvider provider) {
    final query = _textController.text.trim();
    if (query.isNotEmpty) {
      provider.askPesaguardAi(query);
      _textController.clear();
      FocusScope.of(context).unfocus();
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color surfaceColor = isDark ? const Color(0xFF111E35) : Colors.white;
    final Color headerCardBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFEDF2F7);
    final Color inputFieldBg = isDark ? const Color(0xFF111E35) : const Color(0xFFF1F5F9);
    final Color textPrimaryColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color textSecondaryColor = isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        final messages = provider.chatMessages;

        // Trigger auto-scroll whenever message log changes or typing starts
        _scrollToBottom();

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Header Title ---
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'AI Financial Advisory',
                      style: TextStyle(
                        color: textPrimaryColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // --- Live Parameter Header Tag ---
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
                        " Wallet Pool: KSh ${provider.totalBalance.toInt()} | Active Spending Cap: KSh ${provider.dailySpendingLimit.toInt()}",
                        style: TextStyle(
                          color: textSecondaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // --- Scrollable Chat Area ---
                  Expanded(
                    child: messages.isEmpty
                        ? Center(
                      child: Text(
                        "Ask Pesa Guard AI anything about your local finances.",
                        style: TextStyle(color: textSecondaryColor, fontSize: 13),
                      ),
                    )
                        : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        return Align(
                          alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.all(14),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.78,
                            ),
                            decoration: BoxDecoration(
                              color: msg.isUser ? const Color(0xFF1E75FF) : surfaceColor,
                              borderRadius: BorderRadius.circular(12).copyWith(
                                bottomLeft: msg.isUser ? const Radius.circular(12) : const Radius.circular(0),
                                bottomRight: msg.isUser ? const Radius.circular(0) : const Radius.circular(12),
                              ),
                              boxShadow: !isDark && !msg.isUser
                                  ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                )
                              ]
                                  : null,
                            ),
                            child: SelectableText(
                              msg.text,
                              style: TextStyle(
                                color: msg.isUser ? Colors.white : textPrimaryColor,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // --- Dynamic AI Typing Indicator ---
                  if (provider.isAiTyping)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.0,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E75FF)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Pesa Guard AI is analyzing your query...",
                            style: TextStyle(
                              color: textSecondaryColor,
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // --- Input Controller Bar ---
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: inputFieldBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _textController,
                              maxLines: 4,
                              minLines: 1,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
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
                            onPressed: () => _handleSendPrompt(provider),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}