import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/financial_provider.dart';

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlockSuccess;

  const PinLockScreen({super.key, required this.onUnlockSuccess});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _inputPin = "";
  bool _hasError = false;

  void _handleKeyPress(String value) {
    if (_inputPin.length >= 4) return;

    setState(() {
      _hasError = false;
      _inputPin += value;
    });

    if (_inputPin.length == 4) {
      _verifyEnteredPin();
    }
  }

  void _handleBackspace() {
    if (_inputPin.isEmpty) return;

    setState(() {
      _hasError = false;
      _inputPin = _inputPin.substring(0, _inputPin.length - 1);
    });
  }

  void _verifyEnteredPin() {
    final provider = Provider.of<FinancialProvider>(context, listen: false);

    if (_inputPin == provider.masterPin) {
      widget.onUnlockSuccess();
    } else {
      if (!mounted) return;

      setState(() {
        _inputPin = "";
        _hasError = true;
      });

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                'Invalid Master PIN. Please try again.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color buttonBg = isDark ? const Color(0xFF111E35) : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),

            // Header Security Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E75FF).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shield_outlined,
                color: Color(0xFF1E75FF),
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Enter Pesa Guard PIN",
              style: TextStyle(
                color: textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Enter your 4-digit code to access your vault",
              style: TextStyle(
                color: isDark ? const Color(0xFF8E9CB2) : const Color(0xFF64748B),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 32),

            // 4-Digit Indicator Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final bool isFilled = index < _inputPin.length;
                final Color activeBorderColor = _hasError
                    ? Colors.redAccent
                    : const Color(0xFF1E75FF);
                final Color activeFillColor = _hasError
                    ? Colors.redAccent
                    : const Color(0xFF1E75FF);

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: isFilled ? activeFillColor : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isFilled ? activeBorderColor : const Color(0xFF1E75FF).withOpacity(0.4),
                      width: 2,
                    ),
                  ),
                );
              }),
            ),

            const Spacer(),

            // Keypad Grid Container
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 18,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    if (index == 9) return const SizedBox.shrink();
                    if (index == 10) return _buildKeypadButton("0", buttonBg, textPrimary);
                    if (index == 11) {
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _handleBackspace,
                          borderRadius: BorderRadius.circular(100),
                          child: Center(
                            child: Icon(
                              Icons.backspace_outlined,
                              color: textPrimary,
                              size: 22,
                            ),
                          ),
                        ),
                      );
                    }
                    return _buildKeypadButton(
                      (index + 1).toString(),
                      buttonBg,
                      textPrimary,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypadButton(String digit, Color bg, Color textColor) {
    return Material(
      color: bg,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _handleKeyPress(digit),
        child: Center(
          child: Text(
            digit,
            style: TextStyle(
              color: textColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}