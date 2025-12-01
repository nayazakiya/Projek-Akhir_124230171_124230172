import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUsername = 'username';

  static const String keyGamePoints = 'game_points';
  static const String keyDisplayName = 'display_name';

  // avatar emoji (disimpan sebagai index, -1 = pakai inisial)
  static const String keyAvatarIndex = 'avatar_index';

  // ===== LOGIN =====
  static Future<void> setLogin(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyUsername, username);

    // set default display name kalau belum ada
    if (!prefs.containsKey(keyDisplayName)) {
      await prefs.setString(keyDisplayName, username);
    }

    // set default avatar index kalau belum ada
    if (!prefs.containsKey(keyAvatarIndex)) {
      await prefs.setInt(keyAvatarIndex, -1); // -1 = inisial
    }
  }

  static Future<void> clearLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsLoggedIn, false);
    await prefs.remove(keyUsername);
    // Kalau mau benar-benar reset semuanya, bisa juga:
    // await prefs.remove(keyDisplayName);
    // await prefs.remove(keyAvatarIndex);
    // await prefs.remove(keyGamePoints);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsLoggedIn) ?? false;
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUsername);
  }

  // ===== DISPLAY NAME =====
  static Future<void> setDisplayName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyDisplayName, name);
  }

  static Future<String?> getDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyDisplayName);
  }

  // ===== AVATAR INDEX (EMOJI) =====
  static Future<void> setAvatarIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyAvatarIndex, index);
  }

  static Future<int> getAvatarIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyAvatarIndex) ?? -1; // -1 = pakai inisial
  }

  // ===== GAME POINTS =====
  static Future<int> getGamePoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyGamePoints) ?? 0;
  }

  static Future<void> addGamePoints(int delta) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(keyGamePoints) ?? 0;
    await prefs.setInt(keyGamePoints, current + delta);
  }
}
