class ApiConstants {
  // URL base de la API de Laravel (cámbiala por la de tu servidor)
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Auth
  static const String login = '/login';
  static const String logout = '/logout';
  static const String user = '/user';

  // Rutas Generales de acuerdo al archivo de referencia
  static const String enrollments = '/enrollments';
  static const String grades = '/grades';
  static const String payments = '/payments';
  static const String specialties = '/specialties';
  static const String subjects = '/subjects';
  static const String attendances = '/attendances';
  static const String excuses = '/excuses';
  static const String schedules = '/schedules';
}