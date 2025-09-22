enum RequestMethod { get, post, put, patch, delete }

abstract class NetworkInterface {
  Future request<T>(
      {required String path,
        required RequestMethod method,
        dynamic body = const <String, dynamic>{},
        Map<String, dynamic> queryParams = const <String, dynamic>{}});
}
