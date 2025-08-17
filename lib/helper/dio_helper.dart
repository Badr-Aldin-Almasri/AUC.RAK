import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../const/app_contants.dart';
import '../services/shared_preference.dart';
import 'app_endpoints.dart';
import 'package:dio/dio.dart';

class DioHelper {
  static Dio dio = Dio();

  static init() {
    dio = Dio(
      BaseOptions(
        receiveDataWhenStatusError: true,
        baseUrl: AppEndpoints.baseUrl,
        followRedirects: false,
        validateStatus: (status) {
          return status! <= 500;
        },
        headers: {
          "lang": SharedPreferenceHelper.getData(key: AppConstants.userLang) ?? "ar",
          "token": SharedPreferenceHelper.loadUserData().token ?? "",
        },
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(requestHeader: true, requestBody: true, responseBody: true, responseHeader: false, compact: true));
    }
    // dio.interceptors.add(InterceptorsWrapper(onResponse: (e, handler) {
    //   print(e.statusCode);
    //   if(e.statusCode == "401"){
    //     Navigator.pushNamed(context, RouteManager.loginScreen);
    //   }
    // },));
  }

  static Future<Response> getData({Map<String, dynamic>? headers, required String endPoint, Map<String, dynamic>? queryParameters}) async {
    // Ensure headers are updated dynamically before every request
    dio.options.headers = {
      "lang": SharedPreferenceHelper.getData(key: AppConstants.userLang) ?? "ar",
      if (SharedPreferenceHelper.loadUserData().token != null) "token": SharedPreferenceHelper.loadUserData().token,
    };

    print("Updated headers: ${dio.options.headers}");

    return await dio.get(
      endPoint,
      queryParameters: queryParameters,
      options: Options(headers: dio.options.headers),
    );
  }

  static Future<Response> postData({
    Map<String, dynamic>? headers,
    required String endPoint,
    Map<String, dynamic>? queryParameters,
    required Map<String, dynamic> data,
    List<MapEntry<String, MultipartFile>>? files,
  }) async {
    FormData formData = FormData.fromMap(data);

    if (files != null) {
      for (var x in files) {
        formData.files.add(x);
      }
    }

    // Ensure headers are updated dynamically before every request
    dio.options.headers = {
      "lang": SharedPreferenceHelper.getData(key: AppConstants.userLang) ?? "ar",
      if (SharedPreferenceHelper.loadUserData().token != null) "token": SharedPreferenceHelper.loadUserData().token,
    };

    print("Updated headers: ${dio.options.headers}");

    return await dio.post(
      endPoint,
      queryParameters: queryParameters,
      data: formData,
      options: Options(headers: dio.options.headers),
    );
  }
}
