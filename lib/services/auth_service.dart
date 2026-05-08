import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyRole = 'session_role';
  static const _keyPhone = 'session_phone';
  static const _keyName = 'session_name';
  static const _keyLoggedIn = 'session_logged_in';

  // Any 6-digit code is valid (demo mode)
  static bool verifyOtp(String otp) =>
      otp.length == 6 && RegExp(r'^\d{6}$').hasMatch(otp);

  static Future<void> saveSession({
    required String role,
    required String phone,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRole, role);
    await prefs.setString(_keyPhone, phone);
    await prefs.setString(_keyName, name);
    await prefs.setBool(_keyLoggedIn, true);
  }

  static Future<String?> getSavedRole() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(_keyLoggedIn) ?? false;
    if (!loggedIn) return null;
    return prefs.getString(_keyRole);
  }

  static Future<String?> getSavedPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPhone);
  }

  static Future<String> getSavedName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName) ?? 'User';
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRole);
    await prefs.remove(_keyPhone);
    await prefs.remove(_keyName);
    await prefs.setBool(_keyLoggedIn, false);
  }

  static String dashboardRoute(String role) {
    switch (role) {
      case 'farmer': return '/farmer-dashboard';
      case 'logistics': return '/logistics-dashboard';
      case 'vendor': default: return '/vendor-dashboard';
    }
  }
}
