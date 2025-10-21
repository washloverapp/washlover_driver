
import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis_auth/auth_io.dart';


class FCMApi {
  final Ref ref;
  final String _path = 'https://fcm.googleapis.com/v1/projects/com-washlover-mobile/messages:send';

  FCMApi({required this.ref});

  Future<String> _getAccessToken() async {
    final keyManager = getServerKey();
    return await keyManager.setverKey();
  }

  Future<int> sendNotification({
    required String token,
    required String title,
    required String body,
  }) async {
    final dio = Dio();
    var bodyJson = jsonEncode({
      "message": {
        "token": token,
        "notification": {
          "title": title,
          "body": body,
        },
        "data": {
          "click_action": "FLUTTER_NOTIFICATION_CLICK",
          "type": "alert",
        },
      }
    });
    try {
      final accessToken = await _getAccessToken();
      // print('accessToken: \n$accessToken');
      Response response = await dio.post(
        _path,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },

        ),
        data: bodyJson,
      );
      print('response: ${jsonEncode(response.statusCode)}');
      return response.statusCode!;
    } on DioException catch (e, s) {
      // print('response: ${jsonEncode(e.response!.requestOptions.headers)}');
      // print('error response: ${jsonEncode(e.response?.data)}');
      print('error: ${s}');
      return e.response!.statusCode!;
    }
  }
}

final apiFCM = Provider<FCMApi>((ref) => FCMApi(ref: ref));

// class getServerKey {
//   Future<String> setverKey() async {
//     final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
//     final client = await clientViaServiceAccount(
//         ServiceAccountCredentials.fromJson(
//             {
//               "type": "service_account",
//               "project_id": "com-washlover-mobile",
//               "private_key_id": "6a18e4adbfae924c4df495a6bf450982d87ecad9",
//               "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQCYuRrbomj8xXRw\nE5FW+pdi7wgMRQJ0qPefxKfniZjdrGYLwoV1cTDO2FG0xC5xoqZoTeBYpLNRSCfU\nG4x6wD9hhK66dVGbHD9Od5RR1B+soqy0Fb9YfRHbpnwLgzGAr0iGr4RTn8/XJuW1\nX8r5yAMbqMOjZ8z41FVc/vnWC/mbSmYNrRGFF/HhZokuwR6XSnXG8l/uuGqApePn\nB33hjsDLd2T/ryyh0WDP6Y1BzhofJzldi64j4H4j07mMxKud81woR1UD1HPxBjmE\npBg23R062Jj9n5+AKMeq04f4kvBGUCaGdohdorulsRS/ypiYnkLcuL/PY5f/HRrv\nEBnx+mqrAgMBAAECggEANsIX2SwwTIFXsF+zuuX6paRi1FNiAAYdUxGlyiTRxJlt\ntUW3qFY/U8rH8PJuXJwe4kMZ726ORNSEQ07lXZXUo9h49a3e5qiIIlBJw9U0zic9\nmQw7ITUm1ASrcU1G0IcIkBIadglU8iWmMxP3qPuH8cDe9JXhLk6jlMZvOcntYzoJ\nufNB3jkphNJk7/FitXtnlb6kJ+//0ymv+bnvhgUrtRh1Jn6xiSQ/ptHxj5of4Hif\nx3YspvHXddalEIKrsT8K1SpG3Ee80X3AwPeYLQZVVZ27aepnEx7mJjvr4f4ybbBe\nXdm0oYZAwS6Ns98ZCYinQkCaiJSEodMXRkwh0Y9ZEQKBgQDRe3Q9dbGLlVeraF9V\nTZoPJLjCQbx+oEfT5374qDotoQ1adX8lLRSoi8aFF/BMnkRJJeyzdsEt40lkDQQD\nYdjVE8HKW3E+kXIOSmpnnpAMpZJZbNr/gKa9TzokmZydXLjkdFab4d2lzwFn7BCW\nn9WdwqBbCOP3HJlS0IglZhd4fQKBgQC6owhOWJ804S78bbJmGC7aaIwAZVFsoyU5\nYc2UBOuIWvr1LRWkZ5Q0ihsj3MexR7TaCPiYs0iDIhP8058ksejCsV6EYF46hiOl\nt8UxYivgRvl+9CwA4KeoCHkYcG+pp/QUOWNKVmRWtf0ESKjv27LednXyi0lAYJFS\nkuQqWNgARwKBgHuM4ZECIlYeHdf1tgx8uXlnAiVoWgEhDVwYtBV6Ot4Al/ybQgMu\nJHoH/m0vIkY+Li4qVQG/783duMJuvsgz5Iw/m9N6vT7Wz7tH/pvgtDsRSFC/2CZL\nvYv392Xwx6M0NcRgLVjBDVYm0kB1xY7g9D+Ys7UdeD6dunxSi4nrPbqNAoGAWiCg\nwjTJrR+RMRVIMUU8Wvxhn09OIsgmEa/JNtGpbA+DYSKEcQAT8cs/j/Ht/Q5Dp4bt\nhdAOFEVAobcQAwhm/p3opsRivKBKVpyH/XEK/yNHGKeRGFtkmyB8WfDx+1u/4oRU\nDnHpwnXf2VG9Qxc1KXjLPHVGym/XvahxxoFgzcECgYAqN1m876bXjfE26Cvzonqm\nKshKAFkkRaHvhWsR7Q3lu19UVAaG8aNfQoaFECv1Ti55ggf3mEC/509w9tuh1reV\n4Idx4zGKmkm/KY4oNv6TCah2MqceTLzEd3rY8Tq27n095yHms7qz7FoKFRet5ava\n15hPc+qSnzNOnyaxCQnfXg==\n-----END PRIVATE KEY-----\n",
//               "client_email": "firebase-adminsdk-fbsvc@com-washlover-mobile.iam.gserviceaccount.com",
//               "client_id": "116226893362086219985",
//               "auth_uri": "https://accounts.google.com/o/oauth2/auth",
//               "token_uri": "https://oauth2.googleapis.com/token",
//               "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
//               "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40com-washlover-mobile.iam.gserviceaccount.com",
//               "universe_domain": "googleapis.com"
//             }
//
//         ),
//         scopes);
//     final accessserverkey = client.credentials.accessToken.data;
//     return accessserverkey;
//   }
// }

