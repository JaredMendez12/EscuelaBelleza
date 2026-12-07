import 'package:dio/dio.dart';
import '../core/api_constants.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  /// Llama al endpoint de login (POST api/login) referenciado en [backend_structure.txt]
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.client.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      // El backend Laravel con Sanctum debería regresar:
      // { "token": "1|abcdef...", "user": { "id": 1, "role": "admin", ... } }
      if (response.statusCode == 200 && response.data != null) {
        return response.data;
      } else {
        throw Exception('Error en respuesta de login');
      }
    } on DioException catch (e) {
      if (e.response != null && e.response?.statusCode == 422) {
        throw Exception('Credenciales incorrectas o campos inválidos.');
      } else if (e.response != null && e.response?.statusCode == 401) {
        throw Exception('No autorizado. Revisa tus datos.');
      }
      throw Exception('Error de conexión o fallo de red.');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Llama al endpoint de logout (POST api/logout)
  Future<void> logout() async {
    try {
      await _apiService.client.post(ApiConstants.logout);
    } catch (e) {
      // Ignoramos el error en caso de que el token ya esté expirado
    }
  }
}