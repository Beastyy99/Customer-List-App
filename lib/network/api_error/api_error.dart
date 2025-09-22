import 'package:dio/dio.dart';
import 'api_error_model.dart';

class ApiError {
  String? errorDescription = '';
  int errorCode = 0;
  ApiErrorResponse? apiErrorResponse;

  ApiError({required this.errorDescription});

  ApiError.fromDio(Object dioError) {
    _handleError(dioError);
  }

  void _handleError(Object error) {
    if (error is DioException) {
      DioException dioError = error;
      switch (dioError.type) {
        case DioExceptionType.cancel:
          errorDescription = "Request was cancelled";
          break;
        case DioExceptionType.connectionTimeout:
          errorDescription = "Connection timeout";
          break;
        case DioExceptionType.unknown:
          errorDescription = "Connection failed due to internet connection";
          break;
        case DioExceptionType.receiveTimeout:
          errorDescription = "Receive timeout in connection";
          break;
        case DioExceptionType.badResponse:
          if (dioError.response?.statusCode == 439) {
            errorDescription =
                "Client error - the request contains bad syntax or cannot be fulfilled";
            break;
          }
          if (dioError.response?.statusCode == 401) {
            errorDescription = 'Invalid credentials';
            break;
          }
          apiErrorResponse = ApiErrorResponse.fromJson(dioError.response?.data);
          errorDescription = apiErrorResponse?.message ??
              (apiErrorResponse?.error ?? "Oops an error has occurred");

          break;
        case DioExceptionType.sendTimeout:
          errorDescription = "Send timeout in connection";
          break;
        case DioExceptionType.badCertificate:
        // TODO: Handle this case.
        case DioExceptionType.connectionError:
        errorDescription = 'No internet connection';
        break;
      }
    } else {
      errorDescription = "An unexpected error occurred";
    }
  }
}
