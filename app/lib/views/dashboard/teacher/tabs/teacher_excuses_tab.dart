import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/auth_provider.dart';
import '../../../../providers/teacher_provider.dart';

class TeacherExcusesTab extends StatelessWidget {
  const TeacherExcusesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;
    final excuses = provider.excusesByMyStudents;

    return RefreshIndicator(
      onRefresh: () async {
        final teacherId = context.read<AuthProvider>().user?.id;
        if (teacherId != null) {
          await context.read<TeacherProvider>().fetchInitialData(teacherId);
        }
      },
      child: provider.isLoadingExcuses || provider.isLoadingSubjects
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Justificantes',
                  style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Aprobar o rechazar justificantes de tus alumnos',
                  style: TextStyle(color: textMuted),
                ),
                const SizedBox(height: 12),
                if (excuses.isEmpty)
                  Center(
                    child: Text(
                      'No hay justificantes para revisar',
                      style: TextStyle(color: textMuted),
                    ),
                  )
                else
                  ...excuses.map(
                    (excuse) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    excuse.student?.name ?? 'Alumno',
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                _StatusChip(status: excuse.status),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(excuse.reason, style: TextStyle(color: textColor)),
                            const SizedBox(height: 4),
                            Text('Fecha: ${excuse.date}', style: TextStyle(color: textMuted, fontSize: 12)),
                            const SizedBox(height: 10),
                            if (excuse.status == 'pendiente')
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _review(context, excuse.id, 'rechazado'),
                                      child: const Text('Rechazar'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _review(context, excuse.id, 'aprobado'),
                                      child: const Text('Aprobar'),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _review(BuildContext context, int excuseId, String status) async {
    final ok = await context.read<TeacherProvider>().updateExcuseStatus(excuseId, status);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? 'Justificante actualizado' : 'No se pudo actualizar')),
      );
    }
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    if (status == 'aprobado') {
      color = Colors.green;
    } else if (status == 'pendiente') {
      color = Colors.amber;
    } else {
      color = Colors.redAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}
