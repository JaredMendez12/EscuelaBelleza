import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/auth_provider.dart';
import '../../../../providers/teacher_provider.dart';

class TeacherGradesTab extends StatefulWidget {
  const TeacherGradesTab({super.key});

  @override
  State<TeacherGradesTab> createState() => _TeacherGradesTabState();
}

class _TeacherGradesTabState extends State<TeacherGradesTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;
    final grades = provider.gradesByMySubjects.where((g) {
      final q = _query.toLowerCase();
      return (g.student?.name.toLowerCase().contains(q) ?? false) || (g.subject?.name.toLowerCase().contains(q) ?? false);
    }).toList();

    return RefreshIndicator(
      onRefresh: () async {
        final teacherId = context.read<AuthProvider>().user?.id;
        if (teacherId != null) {
          await context.read<TeacherProvider>().fetchInitialData(teacherId);
        }
      },
      child: provider.isLoadingGrades || provider.isLoadingSubjects
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Calificaciones',
                      style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showCreateGradeDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Nueva'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (val) => setState(() => _query = val),
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Buscar por alumno o materia',
                    hintStyle: TextStyle(color: textMuted),
                    prefixIcon: Icon(Icons.search, color: textMuted),
                  ),
                ),
                const SizedBox(height: 12),
                if (grades.isEmpty)
                  Center(
                    child: Text(
                      'No hay calificaciones de tus materias',
                      style: TextStyle(color: textMuted),
                    ),
                  )
                else
                  ...grades.map(
                    (grade) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(
                          grade.student?.name ?? 'Alumno',
                          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${grade.subject?.name ?? 'Materia'} | ${grade.score.toStringAsFixed(1)} | ${grade.type}',
                          style: TextStyle(color: textMuted),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showScoreDialog(context, grade.id, grade.score),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () async {
                                final ok = await context.read<TeacherProvider>().deleteGrade(grade.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(ok ? 'Calificación eliminada' : 'No se pudo eliminar'),
                                    ),
                                  );
                                }
                              },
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

  Future<void> _showScoreDialog(BuildContext context, int gradeId, double currentScore) async {
    final controller = TextEditingController(text: currentScore.toStringAsFixed(1));
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar calificación'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Nueva calificación'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final score = double.tryParse(controller.text);
              if (score == null) return;
              final ok = await context.read<TeacherProvider>().updateGrade(gradeId, score);
              if (context.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok ? 'Calificación actualizada' : 'No se pudo actualizar'),
                  ),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateGradeDialog(BuildContext context) async {
    final scoreCtrl = TextEditingController();
    int? selectedStudentId;
    int? selectedSubjectId;
    String selectedType = 'teorica';

    final provider = context.read<TeacherProvider>();
    final subjects = provider.subjects;
    final students = provider.attendancesByMySubjects
        .where((a) => a.student != null)
        .map((a) => a.student!)
        .toSet()
        .toList();

    if (subjects.isNotEmpty) selectedSubjectId = subjects.first.id;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Nueva calificación'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: selectedStudentId,
                decoration: const InputDecoration(labelText: 'Alumno'),
                items: students.map((s) => DropdownMenuItem<int>(value: s.id, child: Text(s.name))).toList(),
                onChanged: (val) => setModalState(() => selectedStudentId = val),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: selectedSubjectId,
                decoration: const InputDecoration(labelText: 'Materia'),
                items: subjects.map((s) => DropdownMenuItem<int>(value: s.id, child: Text(s.name))).toList(),
                onChanged: (val) => setModalState(() => selectedSubjectId = val),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: scoreCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Calificación'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: const [
                  DropdownMenuItem(value: 'teorica', child: Text('Teórica')),
                  DropdownMenuItem(value: 'practica', child: Text('Práctica')),
                ],
                onChanged: (val) {
                  if (val != null) setModalState(() => selectedType = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                final score = double.tryParse(scoreCtrl.text);
                if (selectedStudentId == null || score == null || selectedSubjectId == null) return;
                final ok = await context
                    .read<TeacherProvider>()
                    .createGrade(selectedStudentId!, selectedSubjectId!, score, selectedType);
                if (context.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ok ? 'Calificación registrada' : 'No se pudo registrar'),
                    ),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
