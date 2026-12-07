import 'user_model.dart';
import 'specialty_model.dart';

class Enrollment {
  final int id;
  final int userId;
  final int specialtyId;
  final String groupName;
  final String specialtyName;
  final UserModel? student;
  final Specialty? specialty;

  Enrollment({
    required this.id,
    this.userId = 0,
    this.specialtyId = 0,
    required this.groupName,
    required this.specialtyName,
    this.student,
    this.specialty,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      specialtyId: json['specialty_id'] ?? 0,
      groupName: json['group_name'] ?? '',
      specialtyName: json['specialty']?['name'] ?? 'Especialidad',
      student: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : (json['student'] != null ? UserModel.fromJson(json['student']) : null),
      specialty: json['specialty'] != null ? Specialty.fromJson(json['specialty']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'specialty_id': specialtyId,
      'group_name': groupName,
    };
  }
}
