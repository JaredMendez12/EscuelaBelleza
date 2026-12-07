import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  final AuthService _authService = AuthService();
  StreamSubscription<bool>? _unauthSubscription;

  UserModel? _user;
  UserModel? get user => _user;

  bool _isLoading = true; // Empieza en true mientras lee de storage
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _initUnauthListener();
  }

  void _initUnauthListener() {
    _unauthSubscription = ApiService.onUnauthenticated.listen((_) {
      // Manejo automático de sesión expirada
      _forceLogout();
    });
  }

  @override
  void dispose() {
    _unauthSubscription?.cancel();
    super.dispose();
  }

  // Verifica asíncronamente si el usuario estaba logueado
  Future<void> checkAuthStatus() async {
    _setLoading(true);
    try {
      final token = await _storage.read(key: 'token');
      final role = await _storage.read(key: 'role');
      final name = await _storage.read(key: 'name');
      final email = await _storage.read(key: 'email');
      final idStr = await _storage.read(key: 'id');

      if (token != null && role != null) {
        _user = UserModel(
          id: int.tryParse(idStr ?? '0') ?? 0,
          name: name ?? 'Usuario',
          email: email ?? '',
          role: role,
        );
      } else {
        _user = null;
      }
    } catch (e) {
      // Evita loop infinito de loading si el secure storage falla en Android.
      _errorMessage = 'No se pudo restaurar la sesión.';
      _user = null;
      debugPrint('checkAuthStatus error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final responseData = await _authService.login(email, password);
      
      final token = responseData['token'];
      final userData = responseData['user'];

      // El backend de prueba podría no mandar el token propiamente si es un mock
      if (token == null) throw Exception('No se recibió token.');
      
      // Sanitizamos y extraemos el rol
      final roleStr = responseData['role'] ?? userData['role'] ?? 'student';
      userData['role'] = roleStr;

      _user = UserModel.fromJson(userData);

      // Guardamos en Secure Storage
      await _storage.write(key: 'token', value: token.toString());
      await _storage.write(key: 'role', value: _user!.role);
      await _storage.write(key: 'name', value: _user!.name);
      await _storage.write(key: 'email', value: _user!.email);
      await _storage.write(key: 'id', value: _user!.id.toString());

      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    await _authService.logout();
    await _clearSession();
    _setLoading(false);
  }

  Future<void> _forceLogout() async {
    _errorMessage = 'Tu sesión ha expirado.';
    await _clearSession();
  }

  Future<void> _clearSession() async {
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'role');
    await _storage.delete(key: 'name');
    await _storage.delete(key: 'email');
    await _storage.delete(key: 'id');
    _user = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
