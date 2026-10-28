import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import '../../widget/app_snack_bar/app_snack_bar.dart';
import '../../utils/log_print.dart';
import 'api.dart';

class ApiServices {
  ApiServices._privateConstructor();
  static final ApiServices _instance = ApiServices._privateConstructor();
  static ApiServices get instance => _instance;

  final _api = AppApi.instance;

  // ==================== GET ====================
  Future<dynamic> getServices(
      String url, {
        int statusCode = 200,
        Map<String, dynamic>? queryParameters,
        dynamic body,
      }) async {
    return _handleRequest(
          () => _api.sendRequest.get(
        url,
        queryParameters: queryParameters,
        data: body,
      ),
      statusCode: statusCode,
    );
  }

  // ==================== POST ====================
  Future<dynamic> postServices({
    required String url,
    dynamic body,
    int statusCodeStart = 200,
    int statusCodeEnd = 299,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    return _handleRequest(
          () => _api.sendRequest.post(url, data: body, queryParameters: query, options: options),
      statusCodeStart: statusCodeStart,
      statusCodeEnd: statusCodeEnd,
    );
  }

  // ==================== PUT ====================
  Future<dynamic> putServices({
    required String url,
    dynamic body,
    int statusCode = 200,
    Map<String, dynamic>? query,
  }) async {
    return _handleRequest(
          () => _api.sendRequest.put(url, data: body, queryParameters: query),
      statusCode: statusCode,
    );
  }

  // ==================== PATCH ====================
  Future<dynamic> patchServices({
    required String url,
    Object? body,
    int statusCode = 200,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    return _handleRequest(
          () => _api.sendRequest.patch(
        url,
        data: body,
        queryParameters: query,
        options: options,
      ),
      statusCode: statusCode,
    );
  }

  // ==================== DELETE ====================
  Future<dynamic> deleteServices({
    required String url,
    Object? body,
    int? statusCode,
    int statusCodeStart = 200,
    int statusCodeEnd = 299,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    return _handleRequest(
      () => _api.sendRequest.delete(
        url,
        data: body,
        queryParameters: query,
        options: options,
      ),
      statusCode: statusCode,
      statusCodeStart: statusCode != null ? null : statusCodeStart,
      statusCodeEnd: statusCode != null ? null : statusCodeEnd,
    );
  }

  // ==================== MULTIPART IMAGE (Multiple / Single Files) ====================
  Future<dynamic> multipartImage(
    String url, {
    Map<String, String> header = const {},
    Map<String, dynamic> body = const {},
    String method = "POST",
    List files = const [],
    int statusCodeStart = 200,
    int statusCodeEnd = 299,
  }) async {
    FormData formData = FormData();

    for (var item in files) {
      if (item is Map) {
        String imageName = item['name']?.toString() ?? "image";
        String? imagePath = item['image']?.toString() ?? item['path']?.toString();
        if (imagePath != null && imagePath.isNotEmpty) {
          File file = File(imagePath);
          String extension = file.path.split('.').last.toLowerCase();
          String? mimeType = lookupMimeType(imagePath);
          String diskFileName = file.path.split(RegExp(r'[/\\]')).last;
          String uploadFileName = item['fileName']?.toString() ??
              (diskFileName.isNotEmpty ? diskFileName : "$imageName.$extension");
          formData.files.add(
            MapEntry(
              imageName,
              await MultipartFile.fromFile(
                imagePath,
                filename: uploadFileName,
                contentType: mimeType != null
                    ? DioMediaType.parse(mimeType)
                    : DioMediaType.parse("image/jpeg"),
              ),
            ),
          );
        }
      }
    }

    body.forEach((key, value) {
      if (value != null) {
        if (value is List) {
          for (var item in value) {
            formData.fields.add(MapEntry(key, item.toString()));
          }
        } else {
          formData.fields.add(MapEntry(key, value.toString()));
        }
      }
    });

    final headers = Map<String, dynamic>.from(header);

    return _handleRequest(
      () => _api.sendRequest.request(
        url,
        data: formData,
        options: Options(
          method: method,
          headers: headers,
        ),
      ),
      statusCodeStart: statusCodeStart,
      statusCodeEnd: statusCodeEnd,
    );
  }

  // ==================== MULTIPART (Single File) ====================
  Future<dynamic> multipart(
    String url, {
    Map<String, String> header = const {},
    Map<String, dynamic> body = const {},
    String method = "POST",
    String imageName = 'image',
    String? imagePath,
    int statusCodeStart = 200,
    int statusCodeEnd = 299,
  }) async {
    FormData formData = FormData();

    if (imagePath != null && imagePath.isNotEmpty) {
      File file = File(imagePath);
      String extension = file.path.split('.').last.toLowerCase();
      String? mimeType = lookupMimeType(imagePath);

      String diskFileName = file.path.split(RegExp(r'[/\\]')).last;
      String uploadFileName = diskFileName.isNotEmpty ? diskFileName : "$imageName.$extension";

      formData.files.add(
        MapEntry(
          imageName,
          await MultipartFile.fromFile(
            imagePath,
            filename: uploadFileName,
            contentType: mimeType != null
                ? DioMediaType.parse(mimeType)
                : DioMediaType.parse("image/jpeg"),
          ),
        ),
      );
    }

    body.forEach((key, value) {
      if (value != null) {
        if (value is List) {
          for (var item in value) {
            formData.fields.add(MapEntry(key, item.toString()));
          }
        } else {
          formData.fields.add(MapEntry(key, value.toString()));
        }
      }
    });

    final headers = Map<String, dynamic>.from(header);

    return _handleRequest(
      () => _api.sendRequest.request(
        url,
        data: formData,
        options: Options(
          method: method,
          headers: headers,
        ),
      ),
      statusCodeStart: statusCodeStart,
      statusCodeEnd: statusCodeEnd,
    );
  }

  // ==================== Core Handler ====================
  Future<dynamic> _handleRequest(
      Future<Response> Function() request, {
        int? statusCode,
        int? statusCodeStart,
        int? statusCodeEnd,
      }) async {
    try {
      final response = await request();
      final code = response.statusCode ?? 0;

      final bool isSuccess = statusCode != null
          ? code == statusCode
          : (statusCodeStart != null && statusCodeEnd != null)
          ? code >= statusCodeStart && code <= statusCodeEnd
          : false;

      if (isSuccess) return response.data ?? {'success': true};

      AppSnackBar.error("Unexpected response: $code");
      return null;
    } on SocketException catch (e) {
      errorLog('SocketException', e);
      AppSnackBar.error("Check your internet connection");
      return null;
    } on TimeoutException catch (e) {
      errorLog('TimeoutException', e);
      AppSnackBar.error("Request timed out. Please try again.");
      return null;
    } on DioException catch (e) {
      return _handleDioException(e);
    } catch (e) {
      errorLog('UnknownException', e);
      AppSnackBar.error("Something went wrong");
      return null;
    }
  }

  // ==================== Dio Error Handler ====================
  Future<dynamic> _handleDioException(DioException e) async {
    errorLog('DioException', e);

    if (e.response != null) {
      // 401 is already handled in AppApi interceptor (token refresh + redirect)
      final message = e.response?.data?["message"];
      AppSnackBar.error(message != null ? "$message" : "Error: ${e.response?.statusCode}");
    } else {
      AppSnackBar.error("Network error. Please check your connection.");
    }

    return null;
  }
}

/// Compatibility wrapper allowing ApiService.multipartImage(...) or ApiService.multipart(...)
/// exactly as used in service_provider.
abstract class ApiService {
  static Future<dynamic> multipartImage(
    String url, {
    Map<String, String> header = const {},
    Map<String, dynamic> body = const {},
    String method = "POST",
    List files = const [],
    int statusCodeStart = 200,
    int statusCodeEnd = 299,
  }) =>
      ApiServices.instance.multipartImage(
        url,
        header: header,
        body: body,
        method: method,
        files: files,
        statusCodeStart: statusCodeStart,
        statusCodeEnd: statusCodeEnd,
      );

  static Future<dynamic> multipart(
    String url, {
    Map<String, String> header = const {},
    Map<String, dynamic> body = const {},
    String method = "POST",
    String imageName = 'image',
    String? imagePath,
    int statusCodeStart = 200,
    int statusCodeEnd = 299,
  }) =>
      ApiServices.instance.multipart(
        url,
        header: header,
        body: body,
        method: method,
        imageName: imageName,
        imagePath: imagePath,
        statusCodeStart: statusCodeStart,
        statusCodeEnd: statusCodeEnd,
      );
}
