import 'package:dio/dio.dart';

class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory AppException.fromDio(DioException exception) {
    final data = exception.response?.data;
    final serverMessage = data is Map<String, dynamic> ? data['message'] : null;
    final message = serverMessage is String && serverMessage.isNotEmpty
        ? serverMessage
        : switch (exception.type) {
            DioExceptionType.connectionTimeout ||
            DioExceptionType.sendTimeout ||
            DioExceptionType.receiveTimeout =>
              'The request timed out. Please try again.',
            DioExceptionType.connectionError =>
              'Unable to connect to the server.',
            _ => 'Something went wrong. Please try again.',
          };
    return AppException(message, statusCode: exception.response?.statusCode);
  }

  @override
  String toString() => message;
}
