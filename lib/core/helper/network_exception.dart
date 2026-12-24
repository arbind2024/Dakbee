import 'package:dio/dio.dart';

class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  const NetworkException(this.message, {this.statusCode});

  factory NetworkException.fromDioException(DioException error) {
    String description;
    int? code = error.response?.statusCode;
    switch (error.type) {
      case DioExceptionType.badResponse:
        final data = error.response?.data;
        if (data is Map<String, dynamic>) {
          final detail = data['message']?.toString() ??
              data['error']?.toString() ??
              data['detail']?.toString();
          description = detail ?? 'Bad Response';
        } else {
          description = 'Bad Response';
        }
        break;
      case DioExceptionType.connectionError:
        description = 'Connection error. Please check your internet.';
        break;
      case DioExceptionType.badCertificate:
        description = 'Bad certificate';
        break;
      case DioExceptionType.sendTimeout:
        description = 'Request Time out';
        break;
      case DioExceptionType.cancel:
        description = 'Request cancelled';
        break;
      case DioExceptionType.connectionTimeout:
        description = 'Connection timeout';
        break;
      case DioExceptionType.receiveTimeout:
        description = 'Receive timeout in connection with API server';
        break;
      case DioExceptionType.transformTimeout:
        description = 'Transform timeout';
        break;
      case DioExceptionType.unknown:
      default:
        description = error.message?.isNotEmpty == true
            ? error.message!
            : 'No internet connection';
        break;
    }
    return NetworkException(description, statusCode: code);
  }

  factory NetworkException.fromMessage(String message) {
    return NetworkException(message);
  }

  @override
  String toString() => message;
}
