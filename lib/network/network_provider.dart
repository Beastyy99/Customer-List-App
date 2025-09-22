import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_error/api_error.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/request_interceptors.dart';
import 'network_interface.dart';

class NetworkProvider extends NetworkInterface {
  String baseUrl;

  NetworkProvider( {this.baseUrl = "", }) {
    if(baseUrl.isEmpty) {
      baseUrl = 'https://dummyjson.com/';
    }
  }


  Dio _dioInstance() {
    Dio dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(milliseconds: 30000),
      receiveTimeout: const Duration(milliseconds: 30000),
    ));

    dio.interceptors.add(LoggingInterceptor());
    dio.interceptors.add(RequestInterceptor());
    return dio;
  }

  @override
  Future<Response> request<T>(
      {required String path,
        required RequestMethod method,
        dynamic body = const <String, dynamic>{},
        Map<String, dynamic> queryParams = const <String, dynamic>{}}) async {
    Response response;

    try {
      switch (method) {
        case RequestMethod.get:
          response =
          await _dioInstance().get(path, queryParameters: queryParams);
          break;
        case RequestMethod.post:
          if (body is FormData) {
            response = await _dioInstance()
                .post(path, data: body, queryParameters: queryParams);
          } else {

            response = await _dioInstance()
                .post(path, data: body, queryParameters: queryParams);
          }
          break;
        case RequestMethod.put:
          response = await _dioInstance()
              .put(path, data: body, queryParameters: queryParams);
          break;
        case RequestMethod.patch:
          response = await _dioInstance()
              .patch(path, data: body, queryParameters: queryParams);
          break;
        case RequestMethod.delete:
          response =
          await _dioInstance().delete(path, queryParameters: queryParams);
          break;
      }
      return response;
    } on DioException catch (e) {
      return Future.error(ApiError.fromDio(e));
    }
  }
}

