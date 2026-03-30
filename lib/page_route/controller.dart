// 1. Define the Authentication Notifier
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washlover_driver/page/Acount/controller.dart';
import 'package:washlover_driver/page/home/controller.dart';
import 'package:washlover_driver/service/apiUrl.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/service/local_storage.dart';

class GetUserDataNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  GetUserDataNotifier(this.ref) : super(AsyncData(Map<String, dynamic>())) {
    // 2. Autologin check on initialization
    getData();
  }

  final Ref ref;
  static const _userKey = 'UserData';

  Future<Map<String, dynamic>> getData() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await Future.delayed(const Duration(seconds: 2));
      try {
        await ref.read(localStorageServiceProvider.notifier).getUsername();
        await ref.read(localStorageServiceProvider.notifier).getPassword();
        print('GetUserDataNotifier');
        final prefs = await SharedPreferences.getInstance();
        final data = prefs.getString(_userKey);
        print(data);

        if (data != null) {
          Map<String, dynamic> userData = json.decode(data);
          Map<String, dynamic> header = {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${userData['token']}',
          };
          final dio = Dio();
          String path = '${apiUrl}/api/member/profile';
          print(path);
          final resApi = await dio.get(
            path,
            options: Options(headers: header, validateStatus: (_) => true),
          );

          print(resApi);
          print(resApi.statusCode);
          if (resApi.statusCode != 200) {
            return Map<String, dynamic>();
          } else {
            ref.read(loadDataProvider.notifier).getLoadData();
            return json.decode(data);
          }
          print('00');
          print(userData);
          ref.read(apiStatusProvider.notifier).get();
          ref.read(loadDataProvider.notifier).getLoadData();
          return userData;
        } else {
          print('11');
          return Map<String, dynamic>(); // Unauthenticated
        }
      } catch (e) {
        print('22');
        return Map<String, dynamic>(); // Un
      }
    });

    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }

  Future<Map<String, dynamic>> logout() async {
    // Clear saved state
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      print('logout');
      Map<String, dynamic> userData = Map<String, dynamic>();
      try {
        final prefs = await SharedPreferences.getInstance();
        final data = prefs.getString(_userKey);
        print(data);
        if (data != null) {
          userData = json.decode(data);
          // Map<String, dynamic> header = {
          //   'Content-Type': 'application/json',
          //   'Authorization': 'Bearer ${userData['token']}',
          // };
          // final dio = Dio();
          // String path = '${apiUrl}/auth/logout';
          // print(path);
          //
          // print(header);
          // final resApi = await dio.post(
          //   path,
          //   options: Options(headers: header, validateStatus: (_) => true),
          // );
          // print(resApi.data);
          // print(resApi.statusCode);
          // if (resApi.statusCode == 200) {
          //   final prefs = await SharedPreferences.getInstance();
          //   await prefs.remove(_userKey);
          //
          //   userData = Map<String, dynamic>();
          // }
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove(_userKey);
          userData = Map<String, dynamic>();
        }
        return userData;
        // Set unauthenticated state
      } catch (e) {
        // print('error : $e');
        rethrow;
      }
    });

    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }
}

final getUserDataProvider = StateNotifierProvider<GetUserDataNotifier, AsyncValue<Map<String, dynamic>>>(
  (ref) => GetUserDataNotifier(ref),
);

final loadDataProvider = StateNotifierProvider<LoadDataNotifier, AsyncValue<void>>((ref) => LoadDataNotifier(ref));

class LoadDataNotifier extends StateNotifier<AsyncValue<void>> {
  LoadDataNotifier(this.ref) : super(AsyncValue.data([]));
  final Ref ref;

  Future<void> getLoadData() async {
    print('getLoadData --- 1');
    state = AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      try {
        await ref.read(localStorageServiceProvider.notifier).getUserData();
        await ref.read(localStorageServiceProvider.notifier).getUsername();
        await ref.read(localStorageServiceProvider.notifier).getPassword();
        await ref.read(localStorageServiceProvider.notifier).saveTokenFcmApi();
        await ref.read(getProfileProvider.notifier).get();
        await ref.read(locationProvider.notifier).getCurrentLocation();
        // await ref.read(getAllDestinationProvider.notifier).get();
        // ref.read(menuSelectedIndex.notifier).changeIndex(0);
        // ref.read(listAscTypeProvider.notifier).get();
        // ref.read(listItemProvider.notifier).get(id: 1);
        // ref.read(listItemWscProvider.notifier).get(id: 1);
      } catch (e) {
        print('error : $e');
        rethrow;
      }
    });
  }
}
