import 'user_model.dart';
import 'schedule_model.dart';

class Subject {
  final int id;
  final int? specialtyId;
  final int? teacherId;
  final String title;
  final String? contentManual;
  final String? materialList;
  final UserModel? teacher;
  final List<ScheduleModel> schedules;

  /// [name] getter for backward compatibility in views
  String get name => title;

  Subject({
    required this.id,
    this.specialtyId,
    this.teacherId,
    required this.title,
    this.contentManual,
    this.materialList,
    this.teacher,
    this.schedules = const [],
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] ?? 0,
      specialtyId: json['specialty_id'],
      teacherId: json['teacher_id'],
      title: json['title'] ?? json['name'] ?? '',
      contentManual: json['content_manual'],
      materialList: json['material_list'],
      teacher: json['teacher'] != null ? UserModel.fromJson(json['teacher']) : null,
      schedules: json['schedules'] != null
          ? (json['schedules'] as List).map((i) => ScheduleModel.fromJson(i)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (specialtyId != null) 'specialty_id': specialtyId,
      if (teacherId != null) 'teacher_id': teacherId,
      'title': title,
      if (contentManual != null) 'content_manual': contentManual,
      if (materialList != null) 'material_list': materialList,
    };
  }
}
