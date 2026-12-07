import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/auth_provider.dart';
import '../../../../providers/teacher_provider.dart';

class TeacherClassesTab extends StatelessWidget {
  const TeacherClassesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    final teacherName = context.watch<AuthProvider>().user?.name ?? 'Docente';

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
              padding: const EdgeInsets.all(16.0),
              children: [
                Text(
                  'Mis Materias',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  teacherName,
                  style: TextStyle(color: textMuted, fontSize: 14),
                ),
                const SizedBox(height: 16),
                if (provider.subjects.isEmpty)
                  Center(
                    child: Text(
                      'No tienes materias asignadas',
                      style: TextStyle(color: textMuted),
                    ),
                  )
                else
                  ...provider.subjects.map(
                    (subject) => Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.name,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ID Materia: ${subject.id}',
                              style: TextStyle(color: textMuted),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    subject.materialList == null || subject.materialList!.isEmpty
                                        ? 'Sin material cargado'
                                        : subject.materialList!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: textMuted, fontSize: 12),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: subject.materialList == null || subject.materialList!.isEmpty
                                      ? null
                                      : () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Materiales: ${subject.materialList}'),
                                            ),
                                          );
                                        },
                                  child: const Text('Ver material'),
                                ),
                              ],
                            ),
                            if (subject.schedules.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 8),
                              Text('Horarios asignados:', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ...subject.schedules.map((sch) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 14, color: Colors.orange),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text('${sch.dayOfWeek} de ${sch.startTime} a ${sch.endTime} (Aula: ${sch.classroom})', style: TextStyle(color: textMuted, fontSize: 13)),
                                    ),
                                  ],
                                ),
                              )),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
