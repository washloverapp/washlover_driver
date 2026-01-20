import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:washlover_driver/service/apiUrl.dart';

class PageNotifier extends StateNotifier<int> {
  PageNotifier() : super(0); // Initial page index is 0

  void setPage(int index) {
    state = index;
  }
}

// Create the StateNotifierProvider
final pageProvider = StateNotifierProvider<PageNotifier, int>((ref) {
  return PageNotifier();
});

class CheckLoginNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  CheckLoginNotifier() : super(AsyncData(Map<String, dynamic>()));

  Future<Map<String, dynamic>> checkLogin(String user, String pass) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      print('checkLogin');
      try {
        final dio = Dio();
        String path = '${apiUrl}/api/auth/token';
        print(path);
        print({'phone': user, 'password': pass});
        final resApi = await dio.post(
          path,
          data: {'phone': user, 'password': pass},
          options: Options(validateStatus: (_) => true),
        );
        // print(resApi);
        // print(resApi.statusCode);
        Map<String, dynamic> res = Map<String, dynamic>();
        if (resApi.statusCode == 200) {
          res = resApi.data;
        }

        // print('response--------------x');

        print(res);
        // return response;

        return res;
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

final checkLoginController = StateNotifierProvider<CheckLoginNotifier, AsyncValue<Map<String, dynamic>>>(
  (ref) => CheckLoginNotifier(),
);

class RegisterNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  RegisterNotifier() : super(AsyncData(Map<String, dynamic>()));

  Future<Map<String, dynamic>> register(String user, String nickname, String pass) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      print('register');
      // try {
      final dio = Dio();
      String path = '${apiUrl}/api/register_driver';
      print(path);
      print({'phone': user, 'nickname': nickname, 'password': pass});
      final resApi = await dio.post(
        path,
        data: {'phone': user, 'nickname': nickname, 'password': pass},
        options: Options(validateStatus: (_) => true),
      );
      print(resApi.data);
      print(resApi.statusCode);
      Map<String, dynamic> res = Map<String, dynamic>();
      // if (resApi.statusCode == 200) {
      res = resApi.data;
      // }

      // print('response--------------x');

      print(res);
      // return response;

      return res;
      // } catch (e) {
      //   // print('error : $e');
      //   rethrow;
      // }
    });

    if (state.hasError) {
      throw "${state.error}";
    }
    return state.value!;
  }
}

final registerController = StateNotifierProvider<RegisterNotifier, AsyncValue<Map<String, dynamic>>>(
  (ref) => RegisterNotifier(),
);
final phoneControllerProvider = StateProvider<TextEditingController>((ref) => TextEditingController());
final passControllerProvider = StateProvider<TextEditingController>((ref) => TextEditingController());
final nameControllerProvider = StateProvider<TextEditingController>((ref) => TextEditingController());
