import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:washlover_driver/service/apiUrl.dart';

class ApiStatusNotifier extends StateNotifier<AsyncValue<bool>> {
  ApiStatusNotifier(this.ref) : super(AsyncValue.data(false));
  final Ref ref;

  Future<void> get() async {
    state = AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      var url = await ref.read(apiStatus).getEndpoint();
      print('apiStatus');
      print(url);
      apiUrl = url;
      print(apiUrl);
      bool res = await ref.read(apiStatus).get();
      return res;
    });
  }
}

final apiStatusProvider = StateNotifierProvider<ApiStatusNotifier, AsyncValue<bool>>(
  (ref) => ApiStatusNotifier(ref),
);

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
      print('StatusApi----x');
      print(apiUrl);

      final dio = Dio();

      final resApi = await dio.get(
        apiUrl,
        options: Options(
          validateStatus: (status) {
            return status != null;
          },
        ),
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

  Future<String> getEndpoint() async {
    try {
      print('getEndpoint');
      print(apiUrlEndpoint);
      final dio = Dio();
      final resApi = await dio.get(
        apiUrlEndpoint,
        //   options: Options(
        //
        //   validateStatus: (status) {
        //     return status != null;
        //   },
        // ),
      );
      // print('resApi----x');
      print(resApi.data);
      // print(resApi.statusCode);
      if (resApi.statusCode == 200) {
        return resApi.data['endpoint'];
      } else {
        return '';
      }
    } catch (ee) {
      print(ee);
      return '';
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
