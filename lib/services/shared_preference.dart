import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../const/app_contants.dart';
import '../models/user_model.dart';

class SharedPreferenceHelper {
  static SharedPreferences? sharedPreferences;

  static init() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  static Future<bool> setData({required String key, required dynamic value}) async {
    if (value is double) {
      return sharedPreferences!.setDouble(key, value);
    }
    if (value is int) {
      return sharedPreferences!.setInt(key, value);
    }
    if (value is String) {
      return sharedPreferences!.setString(key, value);
    } else {
      return sharedPreferences!.setBool(key, value);
    }
  }

  static dynamic getData({required String key}) {
    return sharedPreferences!.get(key);
  }

  static Future<bool> removeData({
    required String key,
  }) async {
    return sharedPreferences!.remove(key);
  }

  static Future<bool> clearCache() async {
    return sharedPreferences!.clear();
  }

  static UserModel loadUserData() {
    var jsonEncode = getData(key: AppConstants.userData);
    UserModel? userModel;
    if (jsonEncode != null) {
      Map<String, dynamic> map = json.decode(jsonEncode);
      userModel = UserModel.fromJson(map);
    } else {
      userModel = UserModel();
    }

    return userModel;
  }
}
