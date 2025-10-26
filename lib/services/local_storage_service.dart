import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _launchCountKey = 'feature_overlay_launch_count';
  static const String _featureUsedKey = 'feature_highlight_used';

  
  static Future<int> getLaunchCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_launchCountKey) ?? 0;
  }


  static Future<void> incrementLaunchCount() async {
    final prefs = await SharedPreferences.getInstance();
    int current = prefs.getInt(_launchCountKey) ?? 0;
    await prefs.setInt(_launchCountKey, current + 1);
  }

  static Future<bool> isFeatureUsed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_featureUsedKey) ?? false;
  }

  static Future<void> markFeatureAsUsed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_featureUsedKey, true);
  }


  static Future<void> resetFeatureHighlight() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_launchCountKey);
    await prefs.remove(_featureUsedKey);
  }

  
  static Future<void> resetLaunchCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_launchCountKey);
  }
}
