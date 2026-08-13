import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../state/financial_provider.dart';

class SpendingLimitBar extends StatelessWidget {
  const SpendingLimitBar({super.key});

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      symbol: 'KSh ',
      decimalDigits: 0,
    ).format(amount);
  }

  // Helper to change color dynamically based on spending threshold
  Color _getProgressColor(double progress) {
    if (progress >= 1.0) {
      return Colors.redAccent;
    } else if (progress >= 0.85) {
      return Colors.orangeAccent;
    }
    return const Color(0xFF1E75FF); // Primary blue
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color cardBackground =
    isDark ? const Color(0xFF111E35) : Colors.white;
    final Color progressTrackBg =
    isDark ? const Color(0xFF0A1424) : const Color(0xFFEDF2F7);
    final Color textPrimaryColor =
    isDark ? Colors.white : const Color(0xFF0F172A);
    final Color textSecondaryColor =
    isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        final double rawProgress = provider.spendingProgressPercentage;
        final double clampedProgress = rawProgress.clamp(0.0, 1.0);
        final int displayPercent = (clampedProgress * 100).toInt();
        final Color activeColor = _getProgressColor(clampedProgress);

        return Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: !isDark
                ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Label + Percentage Readout
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "TODAY'S SPENDING LIMIT",
                    style: TextStyle(
                      color: textSecondaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "$displayPercent%",
                      style: TextStyle(
                        color: activeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Animated Progress Bar Track
              Container(
                height: 14,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: progressTrackBg,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double maxWidth = constraints.maxWidth;
                    final double filledWidth = maxWidth * clampedProgress;

                    return Stack(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          width: filledWidth,
                          height: 14,
                          decoration: BoxDecoration(
                            color: activeColor,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Subtitle Spending Counter
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${_formatCurrency(provider.currentDailySpent)} spent",
                    style: TextStyle(
                      color: textPrimaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Limit: ${_formatCurrency(provider.dailySpendingLimit)}",
                    style: TextStyle(
                      color: textSecondaryColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}