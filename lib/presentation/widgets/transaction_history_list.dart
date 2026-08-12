import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../state/financial_provider.dart';

class TransactionHistoryList extends StatelessWidget {
  const TransactionHistoryList({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine the active brightness profile cleanly
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic color maps that adapt beautifully to Light or Dark configurations
    final Color textPrimaryColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color textSecondaryColor = isDark ? AppColors.textSecondary : const Color(0xFF64748B);
    final Color iconCircleBg = isDark ? const Color(0xFF0A1424) : const Color(0xFFF1F5F9);
    final Color iconCircleBorder = isDark ? Colors.white10 : const Color(0xFFE2E8F0);
    final Color itemDividerColor = isDark ? Colors.white10 : const Color(0xFFE2E8F0);

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        final txs = provider.transactions;

        return Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF111E35) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: !isDark
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "RECENT AUTOMATED TRANSACTIONS",
                style: TextStyle(
                  color: textPrimaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: txs.length,
                //  List item dividers now change between soft light slate and subtle white tints
                separatorBuilder: (context, index) => Divider(color: itemDividerColor, height: 24),
                itemBuilder: (context, index) {
                  final item = txs[index];
                  return Row(
                    children: [
                      //  Clock backgrounds shift gracefully into slate gray circles with matching borders
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: iconCircleBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: iconCircleBorder),
                        ),
                        child: Icon(
                            Icons.access_time,
                            color: textSecondaryColor,
                            size: 16
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                  color: textPrimaryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.time,
                              style: TextStyle(
                                  color: textSecondaryColor,
                                  fontSize: 11
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${item.isDeposit ? '+' : '-'}KSh ${item.amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}",
                        style: TextStyle(
                          // Deposit text remains brand green, withdrawals toggle between primary black or white
                          color: item.isDeposit
                              ? AppColors.mpesaGreen
                              : textPrimaryColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
