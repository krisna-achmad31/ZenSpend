import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'data/models/settings_model.dart';
import 'data/models/transaction_model.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/transaction_provider.dart';
import 'presentation/screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive and Register Adapters
  await Hive.initFlutter();
  Hive.registerAdapter(SettingsModelAdapter());
  Hive.registerAdapter(TransactionModelAdapter());
  
  // Initialize Providers
  final settingsProvider = SettingsProvider();
  await settingsProvider.init();
  
  final transactionProvider = TransactionProvider();
  await transactionProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: transactionProvider),
      ],
      child: const ZenSpendApp(),
    ),
  );
}

class ZenSpendApp extends StatelessWidget {
  const ZenSpendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZenSpend Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.nordicDarkTheme,
      home: const DashboardScreen(),
    );
  }
}
