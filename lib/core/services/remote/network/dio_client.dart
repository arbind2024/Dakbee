import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../../../constants/api_url_constants.dart';
import '../../../constants/shared_prefs_constants.dart';
import '../../../helper/shared_pref_helper.dart';

class DioClient {
  DioClient._();

  static final DioClient instance = DioClient._();

  late final Dio dio = _createDio();
  final Logger _logger = Logger();

  Dio _createDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: ApiUrlsConstant.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
      ),
    );

    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] != true) {
            final token = await SharedPrefHelper.getString(
              SharedPrefs.accessToken,
            );
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          if (kDebugMode) {
            _logger.d(
              '➡️ ${options.method} ${options.baseUrl}${options.path}\n'
              'headers: ${_redactSensitiveData(options.headers)}\n'
              'query: ${_redactSensitiveData(options.queryParameters)}\n'
              'body: ${_formatRequestBody(options.data)}',
            );
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            _logger.d(
              '✅ ${response.statusCode} ${response.requestOptions.path}\n'
              'data: ${_redactSensitiveData(response.data)}',
            );
          }
          handler.next(response);
        },
        onError: (error, handler) async {
          if (kDebugMode) {
            _logger.e(
              '❌ ${error.response?.statusCode} ${error.requestOptions.path}\n'
              'data: ${_redactSensitiveData(error.response?.data)}\n'
              'message: ${error.message}',
            );
          }
          handler.next(error);
        },
      ),
    );

    return client;
  }

  String _formatRequestBody(dynamic data) {
    if (data is! FormData) return _redactSensitiveData(data).toString();

    final fields = <String, dynamic>{
      for (final field in data.fields) field.key: field.value,
    };
    final files = data.files
        .map(
          (entry) => {
            'key': entry.key,
            'filename': entry.value.filename,
            'contentType': entry.value.contentType?.toString(),
            'length': entry.value.length,
          },
        )
        .toList();

    return 'multipart fields: ${_redactSensitiveData(fields)}\n'
        'multipart files: $files';
  }

  dynamic _redactSensitiveData(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(
          key,
          _isSensitiveKey(key.toString())
              ? '******'
              : _redactSensitiveData(item),
        ),
      );
    }
    if (value is List) {
      return value.map(_redactSensitiveData).toList();
    }
    return value;
  }

  bool _isSensitiveKey(String key) {
    final normalized = key.toLowerCase().replaceAll('_', '');
    return normalized.contains('password') ||
        normalized.contains('token') ||
        normalized == 'authorization' ||
        normalized == 'email' ||
        normalized == 'mobile';
  }
}
