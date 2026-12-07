import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/api_constants.dart';

class ApiService {
  // Stream para notificar cierres de sesión por token expirado (401)
  static final StreamController<bool> _unauthController = StreamController<bool>.broadcast();
  static Stream<bool> get onUnauthenticated => _unauthController.stream;

  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.options.baseUrl = ApiConstants.baseUrl;
    _dio.options.headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      // HEADER FUNDAMENTAL PARA NGROK: Salta la pantalla de advertencia
      'ngrok-skip-browser-warning': 'true', 
    };

    // Interceptor para inyectar token 
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // Manejar errores de 401 unauthenticated
          if (e.response?.statusCode == 401) {
            await _storage.delete(key: 'token');
            _unauthController.add(true);
          }
          return handler.next(e);
        }
      ),
    );
  }

  Dio get client => _dio;
}