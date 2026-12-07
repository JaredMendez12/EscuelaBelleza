import 'subject_model.dart';

class ScheduleModel {
  final int id;
  final int subjectId;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String classroom;
  final Subject? subject;

  ScheduleModel({
    required this.id,
    required this.subjectId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.classroom,
    this.subject,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] ?? 0,
      subjectId: json['subject_id'] ?? 0,
      dayOfWeek: json['day_of_week'] ?? '',
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      classroom: json['classroom'] ?? '',
      subject: json['subject'] != null ? Subject.fromJson(json['subject']) : null,
    );
  }
}
