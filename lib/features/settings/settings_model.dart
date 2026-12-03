import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this.dark,
    this.defaultRegion,
    this.debugTripsHost,
  });

  final SharedPreferencesAsync? _prefs;

  static const keyDarkMode = 'darkMode';
  static const keyDefaultRegion = 'defaultRegion';
  static const keyDebugTripsHost = 'debugTripsHost';

  bool dark;
  String? defaultRegion;
  String? debugTripsHost;

  Future<void> setDark(bool value) async {
    if (dark == value) return;
    dark = value;
    notifyListeners();
    await _prefs?.setBool(keyDarkMode, value);
  }

  Future<void> setDefaultRegion(String? region) async {
    final normalized = (region == null || region.isEmpty) ? null : region;
    if (defaultRegion == normalized) return;
    defaultRegion = normalized;
    notifyListeners();
    if (normalized == null) {
      await _prefs?.remove(keyDefaultRegion);
    } else {
      await _prefs?.setString(keyDefaultRegion, normalized);
    }
  }

  Future<void> setDebugTripsHost(String? host) async {
    final normalized = (host == null || host.trim().isEmpty)
        ? null
        : host.trim();
    if (debugTripsHost == normalized) return;
    debugTripsHost = normalized;
    notifyListeners();
    if (normalized == null) {
      await _prefs?.remove(keyDebugTripsHost);
    } else {
      await _prefs?.setString(keyDebugTripsHost, normalized);
    }
  }
}
