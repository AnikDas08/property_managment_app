import 'package:dio/dio.dart';
import '../../constant/app_api_url.dart';
import '../../utils/log/api_log.dart';

/// Non-authenticated Dio client.
/// Used for: login, register, refresh token — any request that does NOT need Bearer token.
class NonAuthApi {
  static final NonAuthApi _instance = NonAuthApi._privateConstructor();
  static NonAuthApi get instance => _instance;
  NonAuthApi._privateConstructor() {
    _initDio();
  }

  final Dio _dio = Dio();

  void _initDio() {
    _dio.options
      ..baseUrl = AppApiUrl.instance.baseUrl
      ..connectTimeout = const Duration(seconds: 60)
      ..sendTimeout = const Duration(seconds: 60)
      ..receiveTimeout = const Duration(seconds: 60)
      ..followRedirects = false
      ..contentType = 'application/json'
      ..headers["Accept"] = "application/json";

    _dio.interceptors.add(apiLog());
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.baseUrl = AppApiUrl.instance.baseUrl;
          return handler.next(options);
        },
        onError: (error, handler) => handler.next(error),
      ),
    );
  }

  Dio get sendRequest => _dio;
}