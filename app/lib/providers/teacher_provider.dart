import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../core/api_constants.dart';
import '../models/attendance_model.dart';
import '../models/excuse_model.dart';
import '../models/grade_model.dart';
import '../models/subject_model.dart';
import '../models/schedule_model.dart';
import '../models/enrollment_model.dart';
import '../services/api_service.dart';

class TeacherProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Subject> subjects = [];
  List<Attendance> attendances = [];
  List<Grade> grades = [];
  List<Excuse> excuses = [];
  List<ScheduleModel> schedules = [];
  List<Enrollment> enrollments = [];

  bool isLoadingSubjects = false;
  bool isLoadingAttendances = false;
  bool isLoadingGrades = false;
  bool isLoadingExcuses = false;
  bool isLoadingSchedules = false;
  bool isLoadingEnrollments = false;
  String? errorMessage;

  List<int> get _teacherSubjectIds => subjects.map((s) => s.id).toSet().toList();

  List<Attendance> get attendancesByMySubjects {
    final ids = _teacherSubjectIds.toSet();
    return attendances.where((a) => a.subject != null && ids.contains(a.subject!.id)).toList();
  }

  List<Grade> get gradesByMySubjects {
    final ids = _teacherSubjectIds.toSet();
    return grades.where((g) => g.subject != null && ids.contains(g.subject!.id)).toList();
  }

  List<Excuse> get excusesByMyStudents {
    final studentIds = <int>{
      ...attendancesByMySubjects.where((a) => a.student != null).map((a) => a.student!.id),
      ...gradesByMySubjects.where((g) => g.student != null).map((g) => g.student!.id),
    };
    return excuses.where((e) => e.student != null && studentIds.contains(e.student!.id)).toList();
  }

  Future<void> fetchInitialData(int teacherId) async {
    await fetchSubjects(teacherId);
    await Future.wait([
      fetchAttendances(),
      fetchGrades(),
      fetchExcuses(),
      fetchSchedules(),
      fetchEnrollments(),
    ]);
  }

  Future<void> fetchSubjects(int teacherId) async {
    isLoadingSubjects = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.subjects);
      if (res.statusCode == 200) {
        final data = res.data['data'] as List;
        subjects = data
            .map((e) => Subject.fromJson(e))
            .where((s) => s.teacher?.id == teacherId)
            .toList();
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
    } finally {
      isLoadingSubjects = false;
      notifyListeners();
    }
  }

  Future<void> fetchSchedules() async {
    isLoadingSchedules = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.schedules);
      if (res.statusCode == 200) {
        final data = res.data['data'] as List;
        final allSchedules = data.map((e) => ScheduleModel.fromJson(e)).toList();
        final ids = _teacherSubjectIds.toSet();
        schedules = allSchedules.where((s) => ids.contains(s.subjectId)).toList();
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
    } finally {
      isLoadingSchedules = false;
      notifyListeners();
    }
  }

  Future<void> fetchAttendances() async {
    isLoadingAttendances = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.attendances);
      if (res.statusCode == 200) {
        final data = res.data['data'] as List;
        attendances = data.map((e) => Attendance.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
    } finally {
      isLoadingAttendances = false;
      notifyListeners();
    }
  }

  Future<void> fetchEnrollments() async {
    isLoadingEnrollments = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.enrollments);
      if (res.statusCode == 200) {
        final data = res.data['data'] as List;
        enrollments = data.map((e) => Enrollment.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
    } finally {
      isLoadingEnrollments = false;
      notifyListeners();
    }
  }

  Future<void> fetchGrades() async {
    isLoadingGrades = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.grades);
      if (res.statusCode == 200) {
        final data = res.data['data'] as List;
        grades = data.map((e) => Grade.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
    } finally {
      isLoadingGrades = false;
      notifyListeners();
    }
  }

  Future<void> fetchExcuses() async {
    isLoadingExcuses = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await _apiService.client.get(ApiConstants.excuses);
      if (res.statusCode == 200) {
        final data = res.data['data'] as List;
        excuses = data.map((e) => Excuse.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
    } finally {
      isLoadingExcuses = false;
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
      errorMessage = e.response?.data['message'] ?? e.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createAttendance(int userId, int subjectId, String date, String status) async {
    try {
      final res = await _apiService.client.post(ApiConstants.attendances, data: {
        'user_id': userId,
        'subject_id': subjectId,
        'date': date,
        'status': status,
      });
      if (res.statusCode == 201 || res.statusCode == 200) {
        await fetchAttendances();
        return true;
      }
      return false;
    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? e.message;
      notifyListeners();
      return false;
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
      errorMessage = e.response?.data['message'] ?? e.message;
      notifyListeners();
      return false;
    }
  }
}
