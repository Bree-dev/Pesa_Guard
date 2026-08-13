import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../state/financial_provider.dart';

class TransactionHistoryList extends StatelessWidget {
  const TransactionHistoryList({super.key});

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      symbol: 'KSh ',
      decimalDigits: 2,
    ).format(amount);
  }

  // Dynamic icon selector based on transaction type/category
  IconData _getCategoryIcon(dynamic item) {
    if (item.isDeposit) return Icons.arrow_downward_rounded;
    if (item.title.toLowerCase().contains('mpesa') ||
        item.title.toLowerCase().contains('m-pesa')) {
      return Icons.phone_android;
    }
    if (item.title.toLowerCase().contains('bank')) {
      return Icons.account_balance;
    }
    return Icons.arrow_upward_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color cardBg = isDark ? const Color(0xFF111E35) : Colors.white;
    final Color textPrimaryColor =
    isDark ? Colors.white : const Color(0xFF0F172A);
    final Color textSecondaryColor =
    isDark ? AppColors.textSecondary : const Color(0xFF64748B);
    final Color iconCircleBg =
    isDark ? const Color(0xFF0A1424) : const Color(0xFFF1F5F9);
    final Color iconCircleBorder =
    isDark ? Colors.white10 : const Color(0xFFE2E8F0);
    final Color itemDividerColor =
    isDark ? Colors.white10 : const Color(0xFFE2E8F0);

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        final txs = provider.transactions;

        return Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: cardBg,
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
              // Section Title Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "RECENT TRANSACTIONS",
                    style: TextStyle(
                      color: textPrimaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (txs.isNotEmpty)
                    Text(
                      "${txs.length} total",
                      style: TextStyle(
                        color: textSecondaryColor,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Empty State Handling
              if (txs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 36,
                          color: textSecondaryColor.withOpacity(0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "No automated transactions recorded yet",
                          style: TextStyle(
                            color: textSecondaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: txs.length,
                  separatorBuilder: (context, index) =>
                      Divider(color: itemDividerColor, height: 20),
                  itemBuilder: (context, index) {
                    final item = txs[index];
                    final bool isDeposit = item.isDeposit;
                    final IconData iconData = _getCategoryIcon(item);

                    return Row(
                      children: [
                        // Category / Direction Icon
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: isDeposit
                                ? AppColors.mpesaGreen.withOpacity(0.12)
                                : iconCircleBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDeposit
                                  ? AppColors.mpesaGreen.withOpacity(0.3)
                                  : iconCircleBorder,
                            ),
                          ),
                          child: Icon(
                            iconData,
                            color: isDeposit
                                ? AppColors.mpesaGreen
                                : textSecondaryColor,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Title & Timestamp
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  color: textPrimaryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.time,
                                style: TextStyle(
                                  color: textSecondaryColor,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Formatted Amount
                        Text(
                          "${isDeposit ? '+' : '-'}${_formatCurrency(item.amount)}",
                          style: TextStyle(
                            color: isDeposit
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