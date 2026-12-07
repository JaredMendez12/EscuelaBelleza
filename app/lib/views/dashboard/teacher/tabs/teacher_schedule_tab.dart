import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/auth_provider.dart';
import '../../../../providers/teacher_provider.dart';
import '../../../../models/schedule_model.dart';

class TeacherScheduleTab extends StatelessWidget {
  const TeacherScheduleTab({super.key});

  static const List<String> _orderedDays = [
    'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo',
  ];

  static const Map<String, String> _dayLabels = {
    'lunes': 'Lunes',
    'martes': 'Martes',
    'miércoles': 'Miércoles',
    'jueves': 'Jueves',
    'viernes': 'Viernes',
    'sábado': 'Sábado',
    'domingo': 'Domingo',
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    // Collect all schedules from teacher's subjects
    final schedules = <ScheduleModel>[];
    for (final subject in provider.subjects) {
      for (final schedule in subject.schedules) {
        schedules.add(schedule);
      }
    }

    // Group by day of week
    final Map<String, List<ScheduleModel>> byDay = {};
    for (final s in schedules) {
      final day = s.dayOfWeek.toLowerCase();
      byDay.putIfAbsent(day, () => []).add(s);
    }

    // Sort entries within each day by start time
    for (final entries in byDay.values) {
      entries.sort((a, b) => a.startTime.compareTo(b.startTime));
    }

    final activeDays = _orderedDays.where((d) => byDay.containsKey(d)).toList();

    return RefreshIndicator(
      onRefresh: () async {
        final teacherId = context.read<AuthProvider>().user?.id;
        if (teacherId != null) {
          await context.read<TeacherProvider>().fetchInitialData(teacherId);
        }
      },
      child: provider.isLoadingSubjects
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Mi Horario',
                  style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Clases organizadas por día',
                  style: TextStyle(color: textMuted),
                ),
                const SizedBox(height: 16),
                if (activeDays.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Text(
                        'No hay horarios asignados',
                        style: TextStyle(color: textMuted),
                      ),
                    ),
                  )
                else
                  ...activeDays.map((day) {
                    final daySchedules = byDay[day]!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _dayLabels[day] ?? day,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...daySchedules.map((s) => _ScheduleCard(
                          schedule: s,
                          textColor: textColor,
                          textMuted: textMuted,
                        )),
                      ],
                    );
                  }),
              ],
            ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final ScheduleModel schedule;
  final Color textColor;
  final Color textMuted;

  const _ScheduleCard({
    required this.schedule,
    required this.textColor,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.schedule,
                color: Theme.of(context).colorScheme.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.subject?.name ?? 'Materia',
                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${schedule.startTime} – ${schedule.endTime}',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  if (schedule.classroom.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.room, size: 13, color: textMuted),
                        const SizedBox(width: 4),
                        Text(schedule.classroom, style: TextStyle(color: textMuted, fontSize: 12)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
