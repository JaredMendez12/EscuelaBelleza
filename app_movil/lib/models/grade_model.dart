import 'subject_model.dart';
import 'user_model.dart';

class Grade {
  final int id;
  final int userId;
  final int subjectId;
  final double score;
  final String type; // 'teorica' o 'practica'
  final Subject? subject;
  final UserModel? student;

  Grade({
    required this.id,
    this.userId = 0,
    this.subjectId = 0,
    required this.score,
    required this.type,
    this.subject,
    this.student,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      subjectId: json['subject_id'] ?? 0,
      score: double.tryParse(json['score'].toString()) ?? 0.0,
      type: json['type'] ?? 'teorica',
      subject: json['subject'] != null ? Subject.fromJson(json['subject']) : null,
      student: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : (json['student'] != null ? UserModel.fromJson(json['student']) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'subject_id': subjectId,
      'score': score,
      'type': type,
    };
  }
}
