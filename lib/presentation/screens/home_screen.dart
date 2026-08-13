import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/biometric_manager.dart';
import '../state/financial_provider.dart';
import '../widgets/dashboard_balance_card.dart';
import '../widgets/spending_limit_bar.dart';
import '../widgets/transaction_history_list.dart';
import 'ai_insights_screen.dart';
import 'analytics_screen.dart';
import 'pin_lock_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isVaultLocked = true;
  bool _showPinPad = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _verifyAppSecurityLock();
    });
  }

  Future<void> _verifyAppSecurityLock() async {
    final bool hardwareReady = await BiometricManager.isBiometricHardwareAvailable();

    if (!mounted) return;

    if (hardwareReady) {
      final bool authenticated = await BiometricManager.authenticateUser();

      if (!mounted) return;

      if (authenticated) {
        setState(() {
          _isVaultLocked = false;
          _showPinPad = false;
        });
      } else {
        setState(() {
          _showPinPad = true;
        });
      }
    } else {
      setState(() {
        _showPinPad = true;
      });
    }
  }

  final List<Widget> _screens = const [
    HomeDashboardView(),
    AnalyticsScreen(),
    AiInsightsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // GATEWAY 1: MANUAL PIN LOCK SCREEN
    if (_isVaultLocked && _showPinPad) {
      return Scaffold(
        backgroundColor: const Color(0xFF070E1B),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white70),
            onPressed: () {
              if (mounted) {
                setState(() => _showPinPad = false);
              }
            },
          ),
        ),
        body: PinLockScreen(
          onUnlockSuccess: () {
            if (mounted) {
              setState(() {
                _isVaultLocked = false;
                _showPinPad = false;
              });
            }
          },
        ),
      );
    }

    // GATEWAY 2: BIOMETRIC AUTHENTICATION HUB
    if (_isVaultLocked) {
      return Scaffold(
        backgroundColor: const Color(0xFF070E1B),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111E35),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF1E75FF).withOpacity(0.25),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1E75FF).withOpacity(0.12),
                          blurRadius: 20,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: const Icon(
                      Icons.security,
                      color: Color(0xFF1E75FF),
                      size: 60,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Pesa Guard Vault Locked",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Verify your identity using an authentication layer below to view your local transaction ledgers safely.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF8E9CB2),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E75FF),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 52),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.fingerprint, size: 22),
                    label: const Text(
                      "Unlock with Fingerprint",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _verifyAppSecurityLock,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24, width: 1.5),
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.dialpad,
                      size: 18,
                      color: Color(0xFF8E9CB2),
                    ),
                    label: const Text(
                      "Use Master PIN Code",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      if (mounted) {
                        setState(() => _showPinPad = true);
                      }
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (mounted) {
            setState(() => _currentIndex = index);
          }
        },
        backgroundColor: isDark ? const Color(0xFF070E1B) : Colors.white,
        selectedItemColor: const Color(0xFF1E75FF),
        unselectedItemColor: isDark ? const Color(0xFF8E9CB2) : const Color(0xFF64748B),
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.psychology_rounded), label: 'AI Insights'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Settings'),
        ],
      ),
    );
  }
}

class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({super.key});

  String _getTimeBasedGreeting() {
    final int currentHour = DateTime.now().hour;
    if (currentHour < 12) return "Good Morning";
    if (currentHour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  void _showOnboardingNameDialog(BuildContext context, FinancialProvider provider, bool isDark) {
    final TextEditingController nameInputController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF111E35) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Text("👋 ", style: TextStyle(fontSize: 18)),
              Text(
                "Welcome to Pesa Guard!",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "What name should your financial budget advisor call you?",
                style: TextStyle(
                  color: isDark ? const Color(0xFF8E9CB2) : const Color(0xFF64748B),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0A1424) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: nameInputController,
                  textCapitalization: TextCapitalization.words,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                    fontSize: 13,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter your name...",
                  ),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E75FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                final input = nameInputController.text.trim();
                if (input.isNotEmpty) {
                  provider.updateProfileName(input);
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text(
                "Get Started",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        if (provider.userName == "User") {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showOnboardingNameDialog(context, provider, isDark);
          });
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              children: [
                // Top App Bar Greeting Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Color(0xFF1E75FF),
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 18,
                            backgroundColor: Color(0xFF111E35),
                            child: Icon(Icons.person, color: Colors.white, size: 20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${_getTimeBasedGreeting()}, ${provider.userName}',
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Stack(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          size: 26,
                        ),
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 7,
                              minHeight: 7,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const DashboardBalanceCard(),
                const SizedBox(height: 16),
                const SpendingLimitBar(),
                const SizedBox(height: 20),

                // Personalized AI Investment Insights Carousel
                _buildAiInsightsSection(context, provider),
                const SizedBox(height: 20),

                const TransactionHistoryList(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAiInsightsSection(BuildContext context, FinancialProvider provider) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surfaceColor = isDark ? const Color(0xFF111E35) : Colors.white;
    final tips = provider.aiRecommendations;
    final bool isLoading = provider.isLoadingRecommendations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "PERSONALIZED AI INSIGHTS",
              style: TextStyle(
                color: Color(0xFF8E9CB2),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            if (isLoading)
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF1E75FF),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (tips.isEmpty && !isLoading)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              "AI is analyzing your spending to generate tips...",
              style: TextStyle(
                color: Color(0xFF8E9CB2),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          SizedBox(
            height: 135,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: tips.length,
              itemBuilder: (context, index) {
                final tip = tips[index];
                return Container(
                  width: 260,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF1E75FF).withOpacity(0.12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: Color(0xFF1E75FF),
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              tip.title,
                              style: TextStyle(
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tip.expectedYield,
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tip.whyText,
                        style: const TextStyle(
                          color: Color(0xFF8E9CB2),
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Text(
                        tip.actionText,
                        style: const TextStyle(
                          color: Color(0xFF1E75FF),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}