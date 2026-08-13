import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/biometric_manager.dart';
import '../state/financial_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _limitController;
  bool _isBiometricEnabled = false;

  @override
  void initState() {
    super.initState();
    final currentLimit =
        Provider.of<FinancialProvider>(context, listen: false).dailySpendingLimit;
    _limitController =
        TextEditingController(text: currentLimit.toInt().toString());
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _showPinDialog(BuildContext context, Color surfaceColor,
      Color inputBg, Color primaryColor, Color secondaryColor) async {
    final TextEditingController pinController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surfaceColor,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Set 4-Digit Master PIN',
            style: TextStyle(
                color: primaryColor,
                fontSize: 15,
                fontWeight: FontWeight.bold),
          ),
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
                color: inputBg, borderRadius: BorderRadius.circular(10)),
            child: TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              style: TextStyle(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8),
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: "",
                hintText: "****",
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text("Cancel", style: TextStyle(color: secondaryColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.progressFill,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final input = pinController.text.trim();
                if (input.length == 4 && double.tryParse(input) != null) {
                  Provider.of<FinancialProvider>(context, listen: false)
                      .updateMasterPin(input);
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fallback Master PIN updated successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PIN must be exactly 4 numeric digits!'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
              child: const Text("Save PIN",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );

    pinController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color surfaceColor = isDark ? const Color(0xFF111E35) : Colors.white;
    final Color inputFieldBg =
    isDark ? const Color(0xFF0A1424) : const Color(0xFFF1F5F9);
    final Color textPrimaryColor =
    isDark ? Colors.white : const Color(0xFF0F172A);
    final Color textSecondaryColor =
    isDark ? AppColors.textSecondary : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings Command Center',
                style: TextStyle(
                    color: textPrimaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // SECTION 1: BUDGET CONFIGURATION SHEET
              _buildSectionHeader(
                  "BUDGET GUARD CONFIGURATION", textSecondaryColor),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "DAILY SPENDING THRESHOLD BUDGET (KSh)",
                      style: TextStyle(
                          color: textSecondaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                                color: inputFieldBg,
                                borderRadius: BorderRadius.circular(10)),
                            child: TextField(
                              controller: _limitController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                  color: textPrimaryColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                              decoration: const InputDecoration(
                                  border: InputBorder.none, isDense: true),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.progressFill,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            double? parsedValue =
                            double.tryParse(_limitController.text);
                            if (parsedValue != null && parsedValue > 0) {
                              Provider.of<FinancialProvider>(context,
                                  listen: false)
                                  .updateDailySpendingLimit(parsedValue);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Daily guard limit updated successfully!'),
                                    backgroundColor: Colors.green),
                              );
                            }
                          },
                          child: const Text("Save",
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // SECTION 2: AUTOMATED SCANNERS PACK
              _buildSectionHeader(
                  "AUTOMATION DATA CHANNELS", textSecondaryColor),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(14)),
                child: Consumer<FinancialProvider>(
                  builder: (context, provider, _) {
                    return Column(
                      children: [
                        SwitchListTile(
                          title: Text("Track Safaricom M-Pesa Alerts",
                              style: TextStyle(
                                  color: textPrimaryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500)),
                          subtitle: Text(
                              "Scans incoming device notification banners for transactions",
                              style: TextStyle(
                                  color: textSecondaryColor, fontSize: 11)),
                          value: provider.isMpesaTrackingEnabled,
                          activeThumbColor: Colors.green,
                          onChanged: (val) =>
                              provider.toggleMpesaTracking(val),
                        ),
                        Divider(
                            color: isDark ? Colors.white10 : Colors.black12,
                            height: 1),
                        SwitchListTile(
                          title: Text("Track Connected Bank Alerts",
                              style: TextStyle(
                                  color: textPrimaryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500)),
                          subtitle: Text(
                              "Extracts deposit indicators from Equity and KCB native push alerts",
                              style: TextStyle(
                                  color: textSecondaryColor, fontSize: 11)),
                          value: provider.isBankTrackingEnabled,
                          activeThumbColor: AppColors.progressFill,
                          onChanged: (val) =>
                              provider.toggleBankTracking(val),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // SECTION 3: DESIGN APPEARANCE CHANNELS
              _buildSectionHeader(
                  "INTERFACE APPEARANCE", textSecondaryColor),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(14)),
                child: Consumer<FinancialProvider>(
                  builder: (context, provider, _) {
                    return SwitchListTile(
                      title: Text("Premium Dark Theme Mode",
                          style: TextStyle(
                              color: textPrimaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(
                          "Swaps app layouts into sapphire dark canvas frames for privacy",
                          style: TextStyle(
                              color: textSecondaryColor, fontSize: 11)),
                      value: provider.isDarkMode,
                      activeThumbColor: AppColors.progressFill,
                      onChanged: (val) => provider.toggleThemeMode(val),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // SECTION 4: SECURITY SELECTORS
              _buildSectionHeader(
                  "SYSTEM SECURITY & AUTHENTICATION", textSecondaryColor),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text("Enable Biometric Protection",
                          style: TextStyle(
                              color: textPrimaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(
                          "Requires your phone Fingerprint Scanner or Face ID validation on launch",
                          style: TextStyle(
                              color: textSecondaryColor, fontSize: 11)),
                      value: _isBiometricEnabled,
                      activeThumbColor: Colors.teal,
                      secondary: Icon(Icons.fingerprint,
                          color: isDark ? Colors.tealAccent : Colors.teal),
                      onChanged: (val) async {
                        if (val) {
                          final bool authenticated =
                          await BiometricManager.authenticateUser();
                          if (!mounted) return;

                          if (authenticated) {
                            setState(() => _isBiometricEnabled = true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Biometric fingerprint security activated successfully!'),
                                  backgroundColor: Colors.teal),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Authentication failed. Fingerprint lock remained off.'),
                                  backgroundColor: Colors.redAccent),
                            );
                          }
                        } else {
                          setState(() => _isBiometricEnabled = false);
                        }
                      },
                    ),
                    Divider(
                        color: isDark ? Colors.white10 : Colors.black12,
                        height: 1),
                    ListTile(
                      leading: Icon(Icons.lock_outline,
                          color: textSecondaryColor),
                      title: Text("Configure App Master Password",
                          style: TextStyle(
                              color: textPrimaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(
                          "Set up a secondary secure numeric PIN fallback layer",
                          style: TextStyle(
                              color: textSecondaryColor, fontSize: 11)),
                      trailing: Icon(Icons.chevron_right,
                          color: textSecondaryColor, size: 18),
                      onTap: () => _showPinDialog(context, surfaceColor,
                          inputFieldBg, textPrimaryColor, textSecondaryColor),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // SECTION 5: DATA PRIVACY CONTROL
              _buildSectionHeader(
                  "DATA PRIVACY CONTROL", textSecondaryColor),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (dialogContext) {
                      return AlertDialog(
                        backgroundColor: surfaceColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        title: Text(
                          "Warning: Clear Storage?",
                          style: TextStyle(
                              color: textPrimaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                        content: Text(
                          "This will permanently delete all your automated transaction ledger records from your phone's memory box. This action cannot be undone.",
                          style: TextStyle(
                              color: textSecondaryColor,
                              fontSize: 13,
                              height: 1.4),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(),
                            child: Text(
                              "No, Cancel",
                              style: TextStyle(
                                  color: textSecondaryColor,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () async {
                              Navigator.of(dialogContext).pop();

                              await Provider.of<FinancialProvider>(
                                  context, listen: false)
                                  .clearAllLocalLedgerData();

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Local vault database purged completely. Balances reset!'),
                                  backgroundColor: Colors.redAccent,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            child: const Text("Yes, Delete",
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.delete_forever,
                              color: Colors.redAccent, size: 18),
                          SizedBox(width: 12),
                          Text("Clear Local Storage Vault",
                              style: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Icon(Icons.chevron_right,
                          color: textSecondaryColor, size: 18)
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5),
    );
  }
}