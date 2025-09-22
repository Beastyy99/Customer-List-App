import 'package:dio/dio.dart';

class RequestInterceptor extends Interceptor {

  RequestInterceptor();

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {

    super.onError(err, handler);
  }
}