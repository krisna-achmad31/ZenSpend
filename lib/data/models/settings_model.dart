import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 1)
class SettingsModel extends HiveObject {
  @HiveField(0)
  String currencyCode;

  SettingsModel({
    required this.currencyCode,
  });
}
