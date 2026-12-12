import 'package:shared_preferences/shared_preferences.dart';

/// Safe accessors for locally stored session values.
///
/// These are lazy top-level finals: they are only read from
/// [SharedPrefHelper] when first used, so importing this file before
/// [SharedPrefHelper.init] has completed is fine. They return null when the
/// store is not ready yet.
final userToken = SharedPrefHelper.getPref('token');
final userID = SharedPrefHelper.getPref('id');

class SharedPrefHelper {
  static SharedPreferences? _sharedPref;

  /// True once [init] has completed successfully.
  static bool get isInitialized => _sharedPref != null;

  static Future<void> init() async {
    _sharedPref ??= await SharedPreferences.getInstance();
  }

  static Future<bool> setStringPref(String key, String value) async {
    final prefs = _sharedPref;
    if (prefs == null) return false;
    return prefs.setString(key, value);
  }

  static Future<bool> setIntPref(String key, int value) async {
    final prefs = _sharedPref;
    if (prefs == null) return false;
    return prefs.setInt(key, value);
  }

  /// Reads a stored value, or null when the store is not ready yet.
  ///
  /// Never throws: screens are sometimes built before [init] finishes (for
  /// example when startup is still restoring the session), and a missing
  /// preference must not take the whole screen down.
  static dynamic getPref(String key) {
    final prefs = _sharedPref;
    if (prefs == null) return null;
    try {
      return prefs.get(key);
    } catch (_) {
      return null;
    }
  }

  static Future<bool> removePref(String key) async {
    final prefs = _sharedPref;
    if (prefs == null) return false;
    return prefs.remove(key);
  }

  static Future<bool> clear() async {
    final prefs = _sharedPref;
    if (prefs == null) return false;
    return prefs.clear();
  }
}
