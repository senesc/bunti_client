import 'dart:async';

import 'package:package_info/package_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesUtil {
  static final PreferencesUtil _instance = PreferencesUtil();
  static PreferencesUtil get getInstance => _instance;

  Future<bool> initComplete;
  int lastVersion;
  int currentVersion;
  List<String> _sessionKeys;

  SharedPreferences _prefs;

  PreferencesUtil() {
    initComplete = _asyncInit();
  }

  Future<bool> _asyncInit() async {
    _prefs = await SharedPreferences.getInstance();
    currentVersion = int.parse((await PackageInfo.fromPlatform()).buildNumber);
    lastVersion = _getLastVersionNumber();
    _setLastVersionNumber(currentVersion);
    return Future.value(true);
  }

  Map<String, Map<String, dynamic>> getStoredSession() {}

  void setStoredSession(String uid, String pid, int count) {}

  void _setLastVersionNumber(int ver) =>
      _prefs.setInt('last_version_number', ver);
  int _getLastVersionNumber() => _prefs.getInt('last_version_number') ?? 0;

  Future<void> setDontShowAgain(bool v) async =>
      await _prefs.setBool('dont_show_again_update_dialog', v);
  bool getDontShowAgain() =>
      _prefs.getBool('dont_show_again_update_dialog') ?? false;
}
