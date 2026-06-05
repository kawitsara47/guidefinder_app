import 'package:shared_preferences/shared_preferences.dart';

class Session {

  // ================= SAVE LOGIN =================
  static Future<void> saveLogin({
    required int userId,
    required String role,
   // required String token,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('user_id', userId);
    await prefs.setString('role', role);

    if (role == "guide") {
      await prefs.setInt('guide_id', userId);
    }

    if (role == "customers") {
      await prefs.setInt('customer_id', userId);
    }

    if (role == "admin" || role == "superadmin") { // ✅ เพิ่ม superadmin
      await prefs.setInt('admin_id', userId);
    }
  }

  // ================= GET USER ID =================
  static Future<int> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id') ?? 0;
  }

  // ================= GET GUIDE ID =================
  static Future<int> getGuideId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('guide_id') ?? 0;
  }

  // ================= GET CUSTOMER ID =================
  static Future<int> getCustomerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('customer_id') ?? 0;
  }

  // ================= GET ADMIN ID =================
  static Future<int> getAdminId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('admin_id') ?? 0;
  }

  // ================= GET ROLE =================
  static Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role') ?? '';
  }

  // ================= IS SUPER ADMIN =================
  static Future<bool> isSuperAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role') == 'superadmin';
  }

  // ================= IS ADMIN =================
  static Future<bool> isAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('role') ?? '';
    return role == 'admin' || role == 'superadmin';
  }

  // ================= LOGOUT =================
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}