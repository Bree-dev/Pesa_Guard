import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/state/financial_provider.dart';
import 'presentation/screens/home_screen.dart';
import 'data/local/database_service.dart';
import 'core/utils/system_receiver.dart';
import 'core/utils/notification_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Hive Local Storage File Vault
  final dbService = DatabaseService();
  await dbService.init();

  //  INITIALIZE THE NOTIFICATIONS PLUGIN ENGINES AND PERMISSIONS HANDLES
  await NotificationManager.init();


  // 2. Load old saved history items from database directly into our state engine
  final financialProvider = FinancialProvider();
  final historicalTxList = dbService.getAllTransactions();
  for (var tx in historicalTxList) {
    financialProvider.addAutomatedTransaction(tx);
  }
  financialProvider.loadPersistedProfileName();

  // 3. Kickstart the background notification listener channel engine
  final receiver = SystemReceiver(financialProvider);
  receiver.startListening();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: financialProvider),
        Provider<DatabaseService>.value(value: dbService),
      ],
      child: const PesaGuardApp(),
    ),
  );
}

class PesaGuardApp extends StatelessWidget {
  const PesaGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to our financial provider to catch theme switches reactively
    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        return MaterialApp(
          title: 'Pesa Guard',
          debugShowCheckedModeBanner: false,

          // Dynamic Theme Engine Configuration
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

          //  Crisp Light Mode Profile Definition
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF8FAFC), // Clean off-white slate background
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E75FF),
              surface: Colors.white, // Cards background
              onSurface: Color(0xFF0F172A), // Dark text for light mode
            ),
          ),

          // Premium Sapphire Dark Mode Profile Definition
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF070E1B), // Sapphire background
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF1E75FF),
              surface: Color(0xFF111E35), // Card background
              onSurface: Colors.white, // Light text for dark mode
            ),
          ),

          home: const HomeScreen(),
        );
      },
    );
  }
}

