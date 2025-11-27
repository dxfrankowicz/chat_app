import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../models/app_user.dart';

class SharedPrefProvider {
  static const userKey = 'USER';

  Future<bool> setUser(AppUser? user) async {
    final prefs = await SharedPreferences.getInstance();

    if (user == null) {
      return prefs.remove(userKey);
    }

    return prefs.setString(userKey, jsonEncode(user.toJson()));
  }

  Future<AppUser?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(userKey);

    if (raw == null) return null;

    return AppUser.fromJson(jsonDecode(raw));
  }
}

class AppUserRepository {
  AppUserRepository(this._prefs);

  final SharedPrefProvider _prefs;

  AppUser? user;

  Future<AppUser?> getUser() async {
    if (user != null) return user;

    user = await _prefs.getUser();
    return user;
  }

  Future<bool> setUser(AppUser appUser) async {
    user = appUser;
    return _prefs.setUser(appUser);
  }

  Future<bool> logout() async {
    user = null;
    return _prefs.setUser(null);
  }
}
