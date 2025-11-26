import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washlover_driver/service/apiUrl.dart';

class ApiStatusNotifier extends StateNotifier<AsyncValue<bool>> {
  ApiStatusNotifier(this.ref) : super(AsyncValue.data(false));
  final Ref ref;

  Future<void> get() async {
    state = AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // var url = await ref.read(apiStatus).getEndpoint();
      final prefs = await SharedPreferences.getInstance();
      final endpoint = prefs.getString('endpoint') ?? '';
      // print('apiStatus');
      // print(url);
      apiUrl = endpoint;
      // print(apiUrl);
      bool res = await ref.read(apiStatus).get();
      return res;
    });
  }
}

final apiStatusProvider = StateNotifierProvider<ApiStatusNotifier, AsyncValue<bool>>((ref) => ApiStatusNotifier(ref));

class DataCollectionPeriodData extends ChangeNotifier {
  //StatusApi
  bool? _apiStatus;

  bool? get apiStatus => _apiStatus;

  set apiStatus(bool? value) {
    _apiStatus = value;
    notifyListeners();
  }
}

final ApiStatus = ChangeNotifierProvider((ref) => DataCollectionPeriodData());

class StatusApi {
  final Ref ref;

  // final String _path = '';
  StatusApi({required this.ref});

  Future<bool> get() async {
    try {
      final dio = Dio();

      final resApi = await dio.get(
        apiUrl,
        // options: Options(
        //   validateStatus: (status) {
        //     return true;
        //   },
        // ),
      );
      print('resApi----x');
      // print(resApi);
      print(resApi.statusCode);
      if (resApi.statusCode == 200) {
        return true;
      } else {
        return false;
      }
      return true;
    } catch (ee) {
      print(ee);
      return false;
    }
  }

  Future<void> getEndpoint() async {
    // try {
    //   print('getEndpoint');
    //   // print(apiUrlEndpoint);
    //   final dio = Dio();
    //   final resApi = await dio.get(
    //     apiUrlEndpoint,
    //     //   options: Options(
    //     //
    //     //   validateStatus: (status) {
    //     //     return status != null;
    //     //   },
    //     // ),
    //   );
    //   // print('resApi----x');
    //   // print(resApi.data);
    //   // print(resApi.statusCode);
    //   if (resApi.statusCode == 200) {
    //     return resApi.data['endpoint'];
    //   } else {
    //     return '';
    //   }
    // } catch (ee) {
    //   print(ee);
    //   return '';
    // }
    final prefs = await SharedPreferences.getInstance();
    String cached = prefs.getString('endpoint') ?? '';
    // ✅ ถ้าไม่มีค่าใน cache → ยิง API ไปโหลด
    try {
      final dio = Dio();
      final response = await dio.get(apiUrlEndpoint);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == true && data['endpoint'] != null) {
          var endpoint = data['endpoint'];
          await prefs.setString('endpoint', endpoint);
          print('🌐 โหลด endpoint ใหม่: $endpoint');
        } else {
          print('❌ API ตอบกลับไม่ถูกต้อง: $data');
        }
      } else {
        print('❌ API status code: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ โหลด endpoint ไม่สำเร็จ: $e');
    }
  }
}

final apiStatus = Provider<StatusApi>((ref) => StatusApi(ref: ref));

class getApiStatus extends StateNotifier<AsyncValue<bool>> {
  getApiStatus() : super(AsyncValue.loading());

  void getApi(int milli_seconds, WidgetRef ref, BuildContext context) async {
    try {
      state = const AsyncValue.loading();
      await Future.delayed(Duration(milliseconds: milli_seconds));
      state = await AsyncValue.guard(() async {
        bool response = await ref.read(apiStatus).get();
        ref.read(ApiStatus).apiStatus = response;
        return response;
      });
    } catch (e) {
      if (kDebugMode) {
        print('error -> $e');
      }
    }
  }
}

final ReStartApiStatus = StateNotifierProvider<getApiStatus, AsyncValue<bool>>((ref) {
  return getApiStatus();
});
