import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:washlover_driver/service/apiUrl.dart';
import 'package:washlover_driver/service/local_storage.dart';

class GetProfile extends StateNotifier<AsyncValue<dynamic>> {
  GetProfile(this.ref) : super(AsyncValue.loading());
  final Ref ref;
  void get() async {
    print('GetProfile');

    try {
      state = const AsyncValue.loading();

      state = await AsyncValue.guard(() async {
        final localStorage = ref.watch(localStorageServiceProvider);
        final userData = localStorage.userData;
        print('userData');
        print(userData);
        if (userData.isNotEmpty) {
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
          // print(resApi.data);
          // print(resApi.statusCode);

          if (resApi.statusCode == 200) {
            Map<String, dynamic> data = resApi.data;

            return data;
          } else {
            throw Exception('Failed to load locations from API');
          }
        } else {
          return [];
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('error -> $e');
      }
    }
  }
}

final getProfileProvider = StateNotifierProvider<GetProfile, AsyncValue<dynamic>>((ref) {
  return GetProfile(ref);
});
