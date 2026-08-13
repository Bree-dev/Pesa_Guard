import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/utils/notification_manager.dart';
import 'core/utils/system_receiver.dart';
import 'data/local/database_service.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/state/financial_provider.dart';

void main() async {
  // 1. Ensure Flutter binding is ready before calling platform channels
  WidgetsFlutterBinding.ensureInitialized();

  // Global uncaught error handling
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('GLOBAL FLUTTER ERROR: ${details.exception}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('UNCAUGHT ASYNC ERROR: $error');
    return true;
  };

  // 2. Instantiate core services
  final dbService = DatabaseService();
  final financialProvider = FinancialProvider();

  // 3. Attempt async startup sequence gracefully
  try {
    await dbService.init();
    await NotificationManager.init();
    await financialProvider.initializeProvider();

    // Start background native SMS/M-Pesa system listener
    final receiver = SystemReceiver(financialProvider, dbService);
    receiver.startListening();
  } catch (e, stackTrace) {
    debugPrint('CRITICAL STARTUP ERROR: $e');
    debugPrint(stackTrace.toString());
  }

  // 4. Launch app with providers mounted
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<FinancialProvider>.value(
          value: financialProvider,
        ),
        Provider<DatabaseService>.value(
          value: dbService,
        ),
      ],
      child: const PesaGuardApp(),
    ),
  );
}

class PesaGuardApp extends StatelessWidget {
  const PesaGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FinancialProvider>(
      builder: (context, provider, child) {
        return MaterialApp(
          title: 'Pesa Guard',
          debugShowCheckedModeBanner: false,
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

          // Light Theme Configuration
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E75FF),
              surface: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
          ),

          // Dark Theme Configuration
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF070E1B),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF1E75FF),
              surface: Color(0xFF111E35),
              onSurface: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
          ),

          home: const HomeScreen(),
        );
      },
    );
  }
}