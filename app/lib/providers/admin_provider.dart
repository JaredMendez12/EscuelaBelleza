import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/grade_model.dart';
import '../models/payment_model.dart';
import '../models/excuse_model.dart';
import '../services/api_service.dart';
import '../core/api_constants.dart';
import '../models/specialty_model.dart';
import '../models/subject_model.dart';
import '../models/user_model.dart';
import '../models/enrollment_model.dart';
import '../models/attendance_model.dart';
import '../models/schedule_model.dart';

class AdminProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Grade> grades = [];
  List<Payment> payments = [];
  List<Excuse> excuses = [];

  bool isLoadingGrades = false;
  bool isLoadingPayments = false;
  bool isLoadingExcuses = false;
  
  // Nuevas propiedades
  List<Specialty> specialties = [];
  List<Subject> subjects = [];
  List<UserModel> users = [];
  List<Enrollment> enrollments = [];
  List<Attendance> attendances = [];
  List<ScheduleModel> schedules = [];

  bool isLoadingSpecialties = false;
  bool isLoadingSubjects = false;
  bool isLoadingUsers = false;
  bool isLoadingEnrollments = false;
  bool isLoadingAttendances = false;
  bool isLoadingSchedules = false;

  String? errorMessage;

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic> && raw['data'] is List) {
      return raw['data'] as List;
    }
    return const [];
  }

  String _dioErrorMessage(DioException e) {
    final status = e.response?.statusCode;
    final serverMsg = e.response?.data is Map<String, dynamic>
        ? (e.response?.data['message']?.toString())
        : null;
    if (status == 401) return 'Sesion expirada. Inicia sesion nuevamente.';
    if (status == 403) return 'No tienes permisos de administrador para esta accion.';
    if (serverMsg != null && serverMsg.isNotEmpty) return serverMsg;
    return e.message ?? 'Error de conexion';
  }

  // Grades
  Future<void> fetchGrades() async {
    isLoadingGrades = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.grades);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        grades = data.map((e) => Grade.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingGrades = false;
      notifyListeners();
    }
  }

  Future<bool> createGrade(int userId, int subjectId, double score, String type) async {
    try {
      final res = await _apiService.client.post(ApiConstants.grades, data: {
        'user_id': userId,
        'subject_id': subjectId,
        'score': score,
        'type': type,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchGrades();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateGrade(int id, double score, [String? type]) async {
    try {
      final Map<String, dynamic> payload = {'score': score};
      if (type != null) payload['type'] = type;

      final res = await _apiService.client.put('${ApiConstants.grades}/$id', data: payload);
      if (res.statusCode == 200) {
        await fetchGrades();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteGrade(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.grades}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        grades.removeWhere((g) => g.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
      notifyListeners();
      return false;
    }
  }

  // Payments
  Future<void> fetchPayments() async {
    isLoadingPayments = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.payments);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        payments = data.map((e) => Payment.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingPayments = false;
      notifyListeners();
    }
  }

  Future<bool> createPayment(int userId, double amount, String date, String status, String concept) async {
    try {
      final res = await _apiService.client.post(ApiConstants.payments, data: {
        'user_id': userId,
        'amount': amount,
        'payment_date': date,
        'status': status,
        'concept': concept,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchPayments();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePayment(int id, double amount, String date, String status, String concept) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.payments}/$id', data: {
        'amount': amount,
        'payment_date': date,
        'status': status,
        'concept': concept,
      });
      if (res.statusCode == 200) {
        await fetchPayments();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePaymentStatus(int id, String status) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.payments}/$id', data: {
        'status': status,
      });
      if (res.statusCode == 200) {
        await fetchPayments();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePayment(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.payments}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        payments.removeWhere((p) => p.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Excuses
  Future<void> fetchExcuses() async {
    isLoadingExcuses = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.excuses);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        excuses = data.map((e) => Excuse.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingExcuses = false;
      notifyListeners();
    }
  }

  Future<bool> updateExcuseStatus(int id, String status) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.excuses}/$id', data: {
        'status': status,
      });
      if (res.statusCode == 200) {
        await fetchExcuses();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExcuse(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.excuses}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        excuses.removeWhere((e) => e.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // ====== NUEVAS FUNCIONES DE ADMINISTRADOR ======

  // Usuarios (Users)
  Future<void> fetchUsers() async {
    isLoadingUsers = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get('/users'); // Assuming /users exists
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        users = data.map((e) => UserModel.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingUsers = false;
      notifyListeners();
    }
  }

  Future<bool> registerUser(String name, String email, String password, String role) async {
    try {
      final res = await _apiService.client.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'role': role,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchUsers();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUser(int id, String name, String email, String role, {String? password}) async {
    try {
      final Map<String, dynamic> data = {
        'name': name,
        'email': email,
        'role': role,
      };
      if (password != null && password.isNotEmpty) {
        data['password'] = password;
        data['password_confirmation'] = password;
      }
      final res = await _apiService.client.put('/users/$id', data: data);
      if (res.statusCode == 200) {
        await fetchUsers();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      final res = await _apiService.client.delete('/users/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        users.removeWhere((u) => u.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Especialidades (Specialties)
  Future<void> fetchSpecialties() async {
    isLoadingSpecialties = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.specialties);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        specialties = data.map((e) => Specialty.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingSpecialties = false;
      notifyListeners();
    }
  }

  Future<bool> createSpecialty(String name, String description) async {
    try {
      final res = await _apiService.client.post(ApiConstants.specialties, data: {
        'name': name,
        'description': description,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchSpecialties();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSpecialty(int id, String name, String description) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.specialties}/$id', data: {
        'name': name,
        'description': description,
      });
      if (res.statusCode == 200) {
        await fetchSpecialties();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSpecialty(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.specialties}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        specialties.removeWhere((s) => s.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Materias (Subjects)
  Future<void> fetchSubjects() async {
    isLoadingSubjects = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.subjects);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        subjects = data.map((e) => Subject.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingSubjects = false;
      notifyListeners();
    }
  }

  Future<bool> createSubject(String title, int? specialtyId, int? teacherId, String? contentManual, String? materialList) async {
    try {
      final res = await _apiService.client.post(ApiConstants.subjects, data: {
        'title': title,
        if (specialtyId != null) 'specialty_id': specialtyId,
        if (teacherId != null) 'teacher_id': teacherId,
        if (contentManual != null && contentManual.isNotEmpty) 'content_manual': contentManual,
        if (materialList != null && materialList.isNotEmpty) 'material_list': materialList,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchSubjects();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSubject(int id, String title, int? specialtyId, int? teacherId, String? contentManual, String? materialList) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.subjects}/$id', data: {
        'title': title,
        if (specialtyId != null) 'specialty_id': specialtyId,
        if (teacherId != null) 'teacher_id': teacherId,
        if (contentManual != null && contentManual.isNotEmpty) 'content_manual': contentManual,
        if (materialList != null && materialList.isNotEmpty) 'material_list': materialList,
      });
      if (res.statusCode == 200) {
        await fetchSubjects();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSubject(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.subjects}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        subjects.removeWhere((s) => s.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Inscripciones (Enrollments)
  Future<void> fetchEnrollments() async {
    isLoadingEnrollments = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.enrollments);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        enrollments = data.map((e) => Enrollment.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingEnrollments = false;
      notifyListeners();
    }
  }

  Future<bool> createEnrollment(int userId, int specialtyId, String groupName) async {
    try {
      final res = await _apiService.client.post(ApiConstants.enrollments, data: {
        'user_id': userId,
        'specialty_id': specialtyId,
        'group_name': groupName,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchEnrollments();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEnrollment(int id, int userId, int specialtyId, String groupName) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.enrollments}/$id', data: {
        'user_id': userId,
        'specialty_id': specialtyId,
        'group_name': groupName,
      });
      if (res.statusCode == 200) {
        await fetchEnrollments();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEnrollment(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.enrollments}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        enrollments.removeWhere((e) => e.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Asistencias (Attendances)
  Future<void> fetchAttendances() async {
    isLoadingAttendances = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.attendances);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        attendances = data.map((e) => Attendance.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingAttendances = false;
      notifyListeners();
    }
  }

  Future<bool> updateAttendanceStatus(int id, String status) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.attendances}/$id', data: {
        'status': status,
      });
      if (res.statusCode == 200) {
        await fetchAttendances();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAttendance(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.attendances}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        attendances.removeWhere((a) => a.id == id);
        notifyListeners();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Horarios (Schedules)
  Future<void> fetchSchedules() async {
    isLoadingSchedules = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.schedules);
      if (res.statusCode == 200) {
        final data = _extractList(res.data);
        schedules = data.map((e) => ScheduleModel.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
    } finally {
      isLoadingSchedules = false;
      notifyListeners();
    }
  }

  Future<bool> createSchedule(int subjectId, String dayOfWeek, String startTime, String endTime, String classroom) async {
    try {
      final res = await _apiService.client.post(ApiConstants.schedules, data: {
        'subject_id': subjectId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'classroom': classroom,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchSchedules(); 
        await fetchSubjects(); 
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSchedule(int id, int subjectId, String dayOfWeek, String startTime, String endTime, String classroom) async {
    try {
      final res = await _apiService.client.put('${ApiConstants.schedules}/$id', data: {
        'subject_id': subjectId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'classroom': classroom,
      });
      if (res.statusCode == 200) {
        await fetchSchedules();
        await fetchSubjects();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSchedule(int id) async {
    try {
      final res = await _apiService.client.delete('${ApiConstants.schedules}/$id');
      if (res.statusCode == 200 || res.statusCode == 204) {
        schedules.removeWhere((s) => s.id == id);
        notifyListeners();
        await fetchSubjects();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = _dioErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
