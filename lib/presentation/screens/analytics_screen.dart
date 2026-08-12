import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../state/financial_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine if the app is currently running in Dark or Light mode
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic color maps that adapt beautifully to Light or Dark configurations
    final Color cardBackground = isDark ? const Color(0xFF111E35) : Colors.white;
    final Color progressTrackBg = isDark ? const Color(0xFF0A1424) : const Color(0xFFEDF2F7);
    final Color textPrimaryColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color textSecondaryColor = isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        final breakdowns = provider.getCategorySpending();

        // Calculate cumulative totals to determine proportional width tracks
        double grandTotalExpenses = breakdowns.fold(0, (sum, item) => sum + item.amount);

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Respects canvas backdrop switches
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spending Analytics',
                    style: TextStyle(
                        color: textPrimaryColor, //  Flips between white and black automatically
                        fontSize: 22,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 📊 Total Aggregated Expenses Card Node Summary
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardBackground, //  Changes seamlessly from dark sapphire to pure white
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: !isDark
                          ? [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'TOTAL MONITORED MONTHLY SPEND',
                            style: TextStyle(
                                color: textSecondaryColor, //  High-contrast secondary typography
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5
                            )
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'KSh ${grandTotalExpenses.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                          style: TextStyle(
                              color: textPrimaryColor, //  Crisp expense balance reading
                              fontSize: 26,
                              fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                  Text(
                      'AUTOMATED CATEGORY DISTRIBUTION',
                      style: TextStyle(
                          color: textSecondaryColor, // Clean Section Header text styling
                          fontSize: 11,
                          fontWeight: FontWeight.bold
                      )
                  ),
                  const SizedBox(height: 16),

                  // Responsive Custom Segment Tracking Bar Chart List Builder Loop
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: breakdowns.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 20),
                    itemBuilder: (context, index) {
                      final item = breakdowns[index];
                      double proportionalRatio = grandTotalExpenses > 0 ? item.amount / grandTotalExpenses : 0.0;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(item.icon, color: item.displayColor, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                      item.categoryName,
                                      style: TextStyle(
                                          color: textPrimaryColor, // Adaptive category label typography
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500
                                      )
                                  ),
                                ],
                              ),
                              Text(
                                  'KSh ${item.amount.toInt()}',
                                  style: TextStyle(
                                      color: textPrimaryColor, //  High contrast numerical values
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold
                                  )
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Track Progress visual layer layout
                          Stack(
                            children: [
                              Container(
                                height: 8,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                    color: progressTrackBg, // Switches tracking slots from dark backdrops to soft light-gray rows
                                    borderRadius: BorderRadius.circular(4)
                                ),
                              ),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  return Container(
                                    height: 8,
                                    width: constraints.maxWidth * proportionalRatio,
                                    decoration: BoxDecoration(
                                        color: item.displayColor,
                                        borderRadius: BorderRadius.circular(4)
                                    ),
                                  );
                                },
                              )
                            ],
                          )
                        ],
                      );
                    },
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
