import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../state/financial_provider.dart';

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlockSuccess;
  const PinLockScreen({super.key, required this.onUnlockSuccess});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _inputPin = "";

  void _handleKeyPress(String value) {
    if (_inputPin.length >= 4) return;
    setState(() => _inputPin += value);
    if (_inputPin.length == 4) _verifyEnteredPin();
  }

  void _handleBackspace() {
    if (_inputPin.isEmpty) return;
    setState(() => _inputPin = _inputPin.substring(0, _inputPin.length - 1));
  }

  void _verifyEnteredPin() {
    final provider = Provider.of<FinancialProvider>(context, listen: false);
    if (_inputPin == provider.masterPin) {
      widget.onUnlockSuccess(); // Unlock the application vault
    } else {
      setState(() => _inputPin = ""); // Flash reset code string layout on failure
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Invalid Master PIN Code. Please try again.'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 1),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shield_outlined, color: Color(0xFF1E75FF), size: 56),
            const SizedBox(height: 16),
            Text(
              "Enter Pesa Guard PIN",
              style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // 🔒 4 Pin Code Dot Node Indicator Array Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                bool isFilled = index < _inputPin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: isFilled ? const Color(0xFF1E75FF) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF1E75FF), width: 2),
                  ),
                );
              }),
            ),
            const SizedBox(height: 48),

            // 🎛️ Responsive Keypad Grid Layout Structure
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  if (index == 9) return const SizedBox.shrink(); // Empty space
                  if (index == 10) return _buildKeypadButton("0", buttonBg, textPrimary);
                  if (index == 11) {
                    return IconButton(
                      icon: Icon(Icons.backspace_outlined, color: textPrimary),
                      onPressed: _handleBackspace,
                    );
                  }
                  return _buildKeypadButton((index + 1).toString(), buttonBg, textPrimary);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypadButton(String digit, Color bg, Color textColor) {
    return InkWell(
      onTap: () => _handleKeyPress(digit),
      borderRadius: BorderRadius.circular(100),
      child: Container(
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Center(
          child: Text(
            digit,
            style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
