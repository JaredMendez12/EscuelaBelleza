import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/enrollment_model.dart';
import '../models/grade_model.dart';
import '../models/attendance_model.dart';
import '../models/payment_model.dart';
import '../models/excuse_model.dart';
import '../models/subject_model.dart';
import '../models/schedule_model.dart';
import '../services/api_service.dart';
import '../core/api_constants.dart';

class StudentProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Enrollment> enrollments = [];
  List<Grade> grades = [];
  List<Attendance> attendances = [];
  List<Payment> payments = [];
  List<Excuse> excuses = [];
  List<Subject> subjects = [];
  List<ScheduleModel> schedules = [];

  bool isLoadingHome = false;
  bool isLoadingAcademic = false;
  bool isLoadingFinance = false;
  bool isLoadingExcuses = false;
  bool isLoadingSchedules = false;
  String? errorMessage;

  Future<void> fetchDashboardInfo() async {
    isLoadingHome = true;
    notifyListeners();
    try {
      final response = await _apiService.client.get(ApiConstants.enrollments);
      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        enrollments = data.map((e) => Enrollment.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching enrollments: $e");
    } finally {
      isLoadingHome = false;
      notifyListeners();
    }
  }

  Future<void> fetchAcademicInfo() async {
    isLoadingAcademic = true;
    notifyListeners();
    try {
      final gradesRes = await _apiService.client.get(ApiConstants.grades);
      if (gradesRes.statusCode == 200) {
        final data = gradesRes.data['data'] as List;
        grades = data.map((e) => Grade.fromJson(e)).toList();
      }

      final attRes = await _apiService.client.get(ApiConstants.attendances);
      if (attRes.statusCode == 200) {
        final data = attRes.data['data'] as List;
        attendances = data.map((e) => Attendance.fromJson(e)).toList();
      }

      final subRes = await _apiService.client.get(ApiConstants.subjects);
      if (subRes.statusCode == 200) {
        final data = subRes.data['data'] as List;
        subjects = data.map((e) => Subject.fromJson(e)).toList();
      }

      final schedRes = await _apiService.client.get(ApiConstants.schedules);
      if (schedRes.statusCode == 200) {
        final data = schedRes.data['data'] as List;
        schedules = data.map((e) => ScheduleModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching academic info: $e");
    } finally {
      isLoadingAcademic = false;
      notifyListeners();
    }
  }

  Future<void> fetchPayments() async {
    isLoadingFinance = true;
    errorMessage = null;
    notifyListeners();
    try {
      final response = await _apiService.client.get(ApiConstants.payments);
      if (response.statusCode == 200) {
        final data = _extractList(response.data);
        payments = data.map((e) => Payment.fromJson(e)).toList();
      } else {
        errorMessage = 'No se pudieron cargar los pagos';
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data['message']?.toString() ?? e.message ?? 'Error al cargar pagos';
      debugPrint("Error fetching payments: $e");
    } catch (e) {
      errorMessage = 'Error al cargar pagos';
      debugPrint("Error fetching payments: $e");
    } finally {
      isLoadingFinance = false;
      notifyListeners();
    }
  }

  Future<void> fetchExcuses() async {
    isLoadingExcuses = true;
    errorMessage = null;
    notifyListeners();
    try {
      final response = await _apiService.client.get(ApiConstants.excuses);
      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        excuses = data.map((e) => Excuse.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching excuses: $e");
    } finally {
      isLoadingExcuses = false;
      notifyListeners();
    }
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      final data = raw['data'];
      if (data is List) return data;
    }
    return const [];
  }

  Future<bool> submitExcuse(String reason, String date, String? filePath) async {
    try {
      FormData formData = FormData.fromMap({
        'reason': reason,
        'date': date,
      });

      if (filePath != null) {
        formData.files.add(
          MapEntry(
            'file_path',
            await MultipartFile.fromFile(filePath),
          ),
        );
      }

      final response = await _apiService.client.post(
        ApiConstants.excuses,
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchExcuses(); 
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error submitting excuse: $e");
      return false;
    }
  }
}
