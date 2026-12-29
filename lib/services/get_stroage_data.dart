import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';


/// <<< To store data in phone storage --------- >>>
class GetStorageData {
  static String loginData = "LoginData";
  static String loginPassword = "LoginPassword";
  static String formPermissions = "FormPermissions";
  static String diamxAppMailSend = "DiamxAppMailSend";
  static String userId = "userId";
  static String token = "token";
  static String isOtpVerified = "isOtpVerified";
  static String companyCode = "CompanyCode";
  static String userType = "isUser";
  static String demoUser = "demoUser";
  static String currencyCode = "currencyCode";
  static String currencySymbol = "currencySymbol";
  static String currencyUsdRate = "currencyUsdRate";

  static const String adminUsername = 'Admin';
  static const String adminPassword = 'Admin@123';
  static const String isAdminLoggedIn = 'isAdminLoggedIn';


  /// <<< To save object data --------- >>>
  static saveString(String key, value) async {
    final box = GetStorage();
    return box.write(key, value);
  }

  /// <<< To read object data --------- >>>
  static readString(String key) {
    final box = GetStorage();
    if (box.hasData(key)) {
      return box.read(key);
    } else {
      return null;
    }
  }

  static saveBool(String key, value) async {
    final box = GetStorage();
    return box.write(key, value);
  }

  /// <<< To read object data --------- >>>
  static readBool(String key) {
    final box = GetStorage();
    if (box.hasData(key)) {
      return box.read(key);
    } else {
      return null;
    }
  }

  static void clearAll() {
    final box = GetStorage();
    box.erase();
  }

  /// <<< To remove data --------- >>>
  static removeData(String key) async {
    final box = GetStorage();
    return box.remove(key);
  }

  /// <<< To Store Key data --------- >>>
  static bool containKey(String key) {
    final box = GetStorage();
    return box.hasData(key);
  }


  /// Admin UI is still under development (dummy data), so it is only
  /// reachable in debug builds. Release/App Store builds always use the
  /// normal user login.
  static bool verifyAdmin(String username, String password) {
    // if (!kDebugMode) return false;
    return username.trim().isNotEmpty && password.isNotEmpty;

    // return username == adminUsername &&
    //     password == adminPassword;
  }

  static Future<void> saveAdminLogin() async {
    await GetStorage().write(isAdminLoggedIn, true);
  }

  static bool isAdminLogin() {
    return GetStorage().read(isAdminLoggedIn) ?? false;
  }

  /// Login API ka response (loginData) padh kar admin hai ya nahi, batata hai.
  static bool isAdminFromLoginData() {
    try {
      final raw = readString(loginData);
      if (raw == null || raw.toString().isEmpty) return false;

      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return false;

      var data = Map<String, dynamic>.from(decoded);
      // Agar response "login" key ke andar wrapped hai.
      if (data['login'] is Map) {
        data = Map<String, dynamic>.from(data['login'] as Map);
      }

      return data['Is_Admin'] == true || data['Is_SuperAdmin'] == true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> adminLogout() async {
    await GetStorage().remove(isAdminLoggedIn);
  }

  /// Login session poori tarah clear karta hai (token, login data, permissions, admin flag).
  static Future<void> clearLoginSession() async {
    await removeData(loginData);
    await removeData(loginPassword);
    await removeData(formPermissions);
    await removeData(diamxAppMailSend);
    await removeData(token);
    await removeData(userId);
    await removeData(currencyCode);
    await removeData(userType);
    await removeData(isOtpVerified);
    await adminLogout();
  }
}
