import 'package:dio/dio.dart';
import '../models/discover_response.dart';
import '../models/scan_response.dart';

class ApiClient {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  static const String apiKey = 'changeme';

  final Dio _dio;

  ApiClient() : _dio = Dio(BaseOptions(baseUrl: baseUrl)) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers['X-API-Key'] = apiKey;
        options.headers['Content-Type'] = 'application/json';
        return handler.next(options);
      },
    ));
  }

  Future<DiscoverResponse> discover({String subnet = 'auto'}) async {
    final response = await _dio.post('/discover', data: {'subnet': subnet});
    return DiscoverResponse.fromJson(response.data);
  }

  Future<ScanResponse> scan(String target) async {
    final response = await _dio.post('/scan', data: {'target': target});
    return ScanResponse.fromJson(response.data);
  }
}
