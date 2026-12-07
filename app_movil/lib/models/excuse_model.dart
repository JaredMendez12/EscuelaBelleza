import 'user_model.dart';

class Excuse {
  final int id;
  final int userId;
  final String reason;
  final String date;
  final String status; // pendiente, aprobado, rechazado
  final String? filePath;
  final UserModel? student;

  Excuse({
    required this.id,
    this.userId = 0,
    required this.reason,
    required this.date,
    required this.status,
    this.filePath,
    this.student,
  });

  factory Excuse.fromJson(Map<String, dynamic> json) {
    return Excuse(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      reason: json['reason'] ?? '',
      date: json['date'] ?? '',
      status: json['status'] ?? 'pendiente',
      filePath: json['file_path'],
      student: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : (json['student'] != null ? UserModel.fromJson(json['student']) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reason': reason,
      'date': date,
    };
  }
}
