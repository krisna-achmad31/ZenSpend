import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/settings_model.dart';

class SettingsProvider with ChangeNotifier {
  static const String _boxName = 'settingsBox';
  static const String _settingsKey = 'userSettings';

  SettingsModel _settings = SettingsModel(currencyCode: 'USD');

  SettingsModel get settings => _settings;

  Future<void> init() async {
    final box = await Hive.openBox<SettingsModel>(_boxName);
    if (box.containsKey(_settingsKey)) {
      _settings = box.get(_settingsKey)!;
    } else {
      await box.put(_settingsKey, _settings);
    }
  }

  Future<void> updateCurrency(String newCurrencyCode) async {
    _settings.currencyCode = newCurrencyCode;
    final box = Hive.box<SettingsModel>(_boxName);
    await box.put(_settingsKey, _settings);
    notifyListeners();
  }
}
