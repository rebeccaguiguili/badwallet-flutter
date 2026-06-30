import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/api_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/auth/screens/phone_input_screen.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/transfers/providers/transfer_provider.dart';
import 'features/transfers/screens/transfer_screen.dart';
import 'features/bills/providers/bills_provider.dart';
import 'features/bills/screens/bills_screen.dart';
import 'features/history/providers/history_provider.dart';
import 'features/history/screens/history_screen.dart';

void main() {
  runApp(const BadWalletApp());
}

class BadWalletApp extends StatelessWidget {
  const BadWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider(apiService)),
        ChangeNotifierProvider(create: (_) => TransferProvider(apiService)),
        ChangeNotifierProvider(create: (_) => BillsProvider(apiService)),
        ChangeNotifierProvider(create: (_) => HistoryProvider(apiService)),
      ],
      child: MaterialApp(
        title: 'BadWallet',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/login': (_) => const PhoneInputScreen(),
          '/dashboard': (_) => const DashboardScreen(),
          '/transfer': (_) => const TransferScreen(),
          '/bills': (_) => const BillsScreen(),
          '/history': (_) => const HistoryScreen(),
        },
      ),
    );
  }
}
