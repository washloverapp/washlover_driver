import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washlover_driver/service/apiUrl.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// In this file, we write all the code needed to store and get data from the
/// local storage using the plugin shared_preferences. In this file,
/// there will be getters and setters for each and every data to be stored
/// in the local storage.
class LocalStorageService extends ChangeNotifier {
  // ignore: non_constant_identifier_names
  LocalStorageService() {
    initialize();
  }

  final String _userDataKey = "UserData";
  Map<String, dynamic> _userData = Map<String, dynamic>();

  Map<String, dynamic> get userData => _userData;

  set userData(Map<String, dynamic> value) {
    _userData = value;
    notifyListeners();
  }

  Future<Map<String, dynamic>?> getUserData() async {
    print('getUserData');
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userDataKey);
    // print('data---------x');
    // print(data);
    if (data != null) {
      _userData = json.decode(data);
    } else {
      _userData = Map<String, dynamic>();
    }

    // print('_userData---------x');
    // print(_userData);
    return _userData;
  }

  Future<void> saveUserData(Map<String, dynamic> data) async {
    userData = data;
    await write(_userDataKey, jsonEncode(data));
  }

  Future<void> saveIsNavigator(bool data) async {
    await writeBool('IsNavigator', data);
  }

  final String _auth_token = "auth_token";
  final String _usernameKey = "username";
  final String _passwordKey = "password";
  final String _rememberKey = "remember";

  // final String _userLoginKey = "userLogin";
  final String _tokenMobileKey = "tokenMobile";
  String? userToken;
  String? _username;
  String? _password;
  bool? _remember;
  String? _tokenMobile;

  get tokenMobile => _tokenMobile;

  bool? get remember => _remember;

  set remember(bool? value) {
    _remember = value;
    notifyListeners();
  }

  String? get username => _username;

  set username(String? value) {
    _username = value;
    notifyListeners();
  }

  String? get password => _password;

  set password(String? value) {
    _password = value;
    notifyListeners();
  }

  static Future<String?> read(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<bool?> readBool(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  static Future<void> write(String key, String value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<void> writeBool(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static Future<void> delete(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> deleteAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    userToken = null;
    // await prefs.clear();
    await prefs.remove(_auth_token);
  }

  Future<void> saveToken(String token) async {
    userToken = token;
    await write(_auth_token, token);
  }

  Future<String?> getToken() async {
    userToken = await read(_auth_token);
    return await read(_auth_token);
  }

  Future<bool> getRemember() async => await readBool(_rememberKey) ?? false;

  Future<void> saveRemember(bool value) async {
    await writeBool(_rememberKey, value);
    remember = value;
  }

  Future<void> saveUsername(String value) async {
    username = value;
    await write(_usernameKey, value);
  }

  Future<String> getUsername() async {
    _username = await read(_usernameKey) ?? '';
    return _username ?? '';
  }

  Future<void> savePassword(String value) async {
    password = value;
    await write(_passwordKey, value);
  }

  //delete user token
  Future<void> deleteToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    userToken = null;
    await prefs.remove(_auth_token);
  }

  Future<String> getPassword() async {
    _password = await read(_passwordKey) ?? '';
    return _password ?? '';
  }

  String? _applicationVersion;

  String? get applicationVersion => _applicationVersion;

  Future<void> initialize() async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    _applicationVersion = packageInfo.version;
    print('packageInfo');
    print(_applicationVersion);
    // final msgService = FirebaseMessaging.instance;
    // await msgService.requestPermission(provisional: true);
    // var token = await msgService.getToken();
    // print('token');
    // print(token);
    // saveTokenMobile(token!);
    // getTokenMobile();
  }

  //svaeTokenMobile
  Future<void> saveTokenMobile(String value) async {
    _tokenMobile = value;
    await write(_tokenMobileKey, value);
  }

  //
  // //getTokenMobile
  Future<String> getTokenMobile() async {
    _tokenMobile = await read(_tokenMobileKey);
    return await read(_tokenMobileKey) ?? '';
  }

  Future<Map<String, dynamic>> saveTokenFcmApi() async {
    final dio = Dio();
    String path = 'https://fcm.washlover.com/api/add-subscription';
    print(path);

    print('saveTokenFcmApi-----sx');
    print(_username);
    print(_password);
    var platform = 'android';
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      platform = 'ios';
    }
    print(platform);
    var subData = {
      'endpoint': "app://${platform}",
      'keys': {'auth': "", 'p256dh': ""},
      'token': _tokenMobile,
      'platform': platform,
    };
    print(_tokenMobile);
    var dataJson = {'customer_id': _username, 'subscription_json': subData};
    final resApi = await dio.post(
      path,
      data: dataJson,
      options: Options(validateStatus: (_) => true),
    );
    print('resApi-------saveTokenFcmApi');
    print(resApi);
    print('resApi-------saveTokenFcmApi==x');
    print(resApi.statusCode);
    Map<String, dynamic> res = Map<String, dynamic>();
    if (resApi.statusCode == 200) {
      res = resApi.data;
    }
    return {};
  }
}

final localStorageServiceProvider = ChangeNotifierProvider((ref) => LocalStorageService());
