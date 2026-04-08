import 'dart:convert';

import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/features/auth/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class AuthLocalDataSource {
  Future<UserModel> getCachedUser();
  Future<void> cacheUser(UserModel user);
  Future<void> clearCachedUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({required SharedPreferences preferences})
      : _prefs = preferences;

  static const _userJsonKey = 'auth_cached_user_json';

  final SharedPreferences _prefs;

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      await _prefs.setString(_userJsonKey, jsonEncode(user.toJson()));
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<void> clearCachedUser() async {
    try {
      await _prefs.remove(_userJsonKey);
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getCachedUser() async {
    try {
      final raw = _prefs.getString(_userJsonKey);
      if (raw == null || raw.isEmpty) {
        throw CacheException(message: 'No cached user found');
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(message: e.toString());
    }
  }
}
