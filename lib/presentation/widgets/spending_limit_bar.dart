import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../state/financial_provider.dart';

class SpendingLimitBar extends StatelessWidget {
  const SpendingLimitBar({super.key});

  @override
  Widget build(BuildContext context) {
    // 🌗 Detect if the app is currently running in Dark or Light mode
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic adaptive layout colors
    final Color cardBackground = isDark ? const Color(0xFF111E35) : Colors.white;
    final Color progressTrackBg = isDark ? const Color(0xFF0A1424) : const Color(0xFFEDF2F7);
    final Color textSecondaryColor = isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        double progress = provider.spendingProgressPercentage;
        int displayPercent = (progress * 100).toInt();

        return Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: cardBackground, // 👈 FIXED: Changes seamlessly from dark to pure white
            borderRadius: BorderRadius.circular(16),
            boxShadow: !isDark
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "TODAY'S SPENDING LIMIT PROGRESS",
                style: TextStyle(
                  color: textSecondaryColor, // 👈 FIXED: Turns dark slate grey for high contrast readability
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 20,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: progressTrackBg, // 👈 FIXED: Changes track background from midnight blue to soft slate gray
                  borderRadius: BorderRadius.circular(10),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double maxWidth = constraints.maxWidth;
                    double filledWidth = maxWidth * progress;

                    return Stack(
                      children: [
                        Container(
                          width: filledWidth > maxWidth ? maxWidth : (filledWidth < 0 ? 0 : filledWidth),
                          height: 20,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E75FF), // Beautiful deep blue progress filler remains vivid
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12.0),
                            child: Text(
                              "$displayPercent%",
                              style: TextStyle(
                                // 👈 FIXED: Percentage text automatically switches to white over blue track or grey over track
                                color: progress > 0.8 || isDark ? Colors.white : const Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "KSh ${provider.currentDailySpent.toInt()} spent of KSh ${provider.dailySpendingLimit.toInt()} limit",
                style: TextStyle(
                  color: textSecondaryColor, // 👈 FIXED: Dynamically adjusts for clear readability
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
