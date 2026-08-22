import 'package:dio/dio.dart';
import 'package:eshop_flutter_demo/core/config/app_config.dart';
import 'package:eshop_flutter_demo/core/network/auth_interceptor.dart';
import 'package:eshop_flutter_demo/core/storage/secure_storage_service.dart';

class ApiClient {
  ApiClient(SecureStorageService storage)
    : dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json'},
        ),
      )..interceptors.add(AuthInterceptor(storage));

  final Dio dio;
}
