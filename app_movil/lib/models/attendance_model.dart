import 'user_model.dart';
import 'subject_model.dart';

class Attendance {
  final int id;
  final int userId;
  final int subjectId;
  final String date;
  final String status; // presente, falta, retardo, justificado
  final UserModel? student;
  final Subject? subject;

  Attendance({
    required this.id,
    this.userId = 0,
    this.subjectId = 0,
    required this.date,
    required this.status,
    this.student,
    this.subject,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      subjectId: json['subject_id'] ?? 0,
      date: json['date'] ?? '',
      status: json['status'] ?? 'desconocido',
      student: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : (json['student'] != null ? UserModel.fromJson(json['student']) : null),
      subject: json['subject'] != null ? Subject.fromJson(json['subject']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'subject_id': subjectId,
      'date': date,
      'status': status,
    };
  }
}
