import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:heroicons/heroicons.dart';
import '../../core/theme.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const HeroIcon(HeroIcons.currencyDollar, color: AppTheme.accentColor),
                  title: const Text('Select Default Currency'),
                  subtitle: Text(settingsProvider.settings.currencyCode),
                  trailing: const HeroIcon(HeroIcons.chevronRight, size: 20),
                  onTap: () {
                    showCurrencyPicker(
                      context: context,
                      showFlag: true,
                      showCurrencyName: true,
                      showCurrencyCode: true,
                      onSelect: (Currency currency) {
                        settingsProvider.updateCurrency(currency.code);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
