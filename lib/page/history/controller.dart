import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:washlover_driver/service/apiUrl.dart';
import 'package:washlover_driver/service/local_storage.dart';

class GetHistory extends StateNotifier<AsyncValue<List<dynamic>>> {
  GetHistory(this.ref) : super(AsyncValue.loading());
  final Ref ref;

  void get() async {
    print('GetHistory');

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
          String path = '${apiUrl}/api/history';
          print(path);
          final resApi = await dio.get(
            path,
            options: Options(headers: header, validateStatus: (_) => true),
          );

          print(resApi);
          // print(resApi.data);
          // print(resApi.statusCode);

          if (resApi.statusCode == 200) {
            List<dynamic> listData = resApi.data;
            for (int i = 0; i < listData.length; i++) {
              var jobs_status = listData[i]['status'];
              var jobs_msg = 'Loading...';
              var btn_jobs = 'btn-outline-secondary';
              var btn_disable = 'disabled';
              var jobs_titles = 'งานใหม่';

              if (jobs_status == 1) {
                jobs_titles = 'มีงานใหม่';
                jobs_msg = 'รับงาน';
                btn_jobs = ' btn-success';
                btn_disable = '';
              }
              if (jobs_status == 2) {
                jobs_titles = 'ดำเนินการ';
                jobs_msg = 'รับงานแล้ว';
                btn_jobs = ' btn-info';
                btn_disable = '';
              }
              if (jobs_status == 3) {
                jobs_titles = 'ไกล้เสร็จแล้ว';
                jobs_msg = 'กำลังส่ง';
                btn_jobs = ' btn-warning';
                btn_disable = '';
              }
              if (jobs_status == 4) {
                jobs_titles = 'ส่งแล้ว';
                jobs_msg = 'เสร็จแล้ว';
                btn_jobs = ' btn-danger';
                btn_disable = 'disabled';
              }
              listData[i]['jobs_titles'] = jobs_titles;
              listData[i]['jobs_msg'] = jobs_msg;
            }
            return listData;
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

final getHistoryProvider = StateNotifierProvider<GetHistory, AsyncValue<List<dynamic>>>((ref) {
  return GetHistory(ref);
});
