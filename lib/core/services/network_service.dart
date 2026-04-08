import 'package:dio/dio.dart';

/// Optional REST client for third-party APIs (Appwrite uses the native SDK).
class NetworkService {
  NetworkService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Dio get client => _dio;
}
