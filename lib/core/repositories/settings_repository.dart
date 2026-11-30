import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  const SettingsRepository(this._preferences);

  static const String _historyEnabledKey = 'history_enabled';
  static const String _vibrationEnabledKey = 'vibration_enabled';

  final SharedPreferences _preferences;

  bool get isHistoryEnabled =>
      _preferences.getBool(_historyEnabledKey) ?? true;

  bool get isVibrationEnabled =>
      _preferences.getBool(_vibrationEnabledKey) ?? true;

  Future<void> setHistoryEnabled(bool enabled) async {
    await _preferences.setBool(_historyEnabledKey, enabled);
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    await _preferences.setBool(_vibrationEnabledKey, enabled);
  }
}
