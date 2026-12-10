import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs);
  final SharedPreferences _prefs;
  bool darkMode = false;
  String defaultFilter = 'All';
  String? photoPath;

  static Future<SettingsModel> load() async {
    final prefs = await SharedPreferences.getInstance();
    final model = SettingsModel(prefs);
    model.darkMode = prefs.getBool('darkMode') ?? false;
    model.defaultFilter = prefs.getString('defaultFilter') ?? 'All';
    model.photoPath = prefs.getString('photoPath');
    return model;
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await _prefs.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> setDefaultFilter(String value) async {
    defaultFilter = value;
    await _prefs.setString('defaultFilter', value);
    notifyListeners();
  }

  Future<void> setPhotoPath(String? value) async {
    photoPath = value;
    if (value == null) {
      await _prefs.remove('photoPath');
    } else {
      await _prefs.setString('photoPath', value);
    }
    notifyListeners();
  }
}
