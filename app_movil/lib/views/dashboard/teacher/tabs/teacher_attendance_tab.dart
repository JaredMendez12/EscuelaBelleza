import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../providers/auth_provider.dart';
import '../../../../providers/teacher_provider.dart';
import '../../../../models/attendance_model.dart';
import '../../../../models/user_model.dart';

class TeacherAttendanceTab extends StatefulWidget {
  const TeacherAttendanceTab({super.key});

  @override
  State<TeacherAttendanceTab> createState() => _TeacherAttendanceTabState();
}

class _TeacherAttendanceTabState extends State<TeacherAttendanceTab> {
  int? _selectedSubjectId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    final today = "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";

    // Extraer alumnos de la especialidad correspondiente a la materia
    final selectedSubject = _selectedSubjectId != null
        ? provider.subjects.where((s) => s.id == _selectedSubjectId).firstOrNull
        : null;

    final students = selectedSubject != null
        ? provider.enrollments
            .where((e) => e.specialtyId == selectedSubject.specialtyId && e.student != null)
            .map((e) => e.student!)
            .toList()
        : <UserModel>[];

    return RefreshIndicator(
      onRefresh: () async {
        final teacherId = context.read<AuthProvider>().user?.id;
        if (teacherId != null) {
          await context.read<TeacherProvider>().fetchInitialData(teacherId);
        }
      },
      child: provider.isLoadingAttendances || provider.isLoadingSubjects || provider.isLoadingEnrollments
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text(
                  'Pase de Lista Rápido',
                  style: GoogleFonts.inter(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Hoy: $today',
                  style: GoogleFonts.inter(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Selector de Materia
                DropdownButtonFormField<int>(
                  value: _selectedSubjectId,
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  style: GoogleFonts.inter(color: textColor),
                  decoration: InputDecoration(
                    labelText: 'Selecciona una Materia',
                    labelStyle: GoogleFonts.inter(color: textMuted),
                    prefixIcon: Icon(Icons.book, color: textMuted),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                  items: provider.subjects
                      .map((s) => DropdownMenuItem<int>(
                            value: s.id,
                            child: Text(s.title, style: TextStyle(color: textColor)),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedSubjectId = val;
                    });
                  },
                ),
                const SizedBox(height: 24),

                if (_selectedSubjectId == null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'Selecciona una materia para ver la lista de alumnos.',
                        style: GoogleFonts.inter(color: textMuted),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else if (students.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'No hay alumnos inscritos en la especialidad de esta materia.',
                        style: GoogleFonts.inter(color: textMuted),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...students.map((student) {
                    // Buscar si ya existe asistencia para hoy
                    final existingAttendance = provider.attendances.where(
                      (a) => a.student?.id == student.id && a.subject?.id == selectedSubject!.id && a.date == today
                    ).firstOrNull;

                    final isPresent = existingAttendance?.status == 'presente';
                    final isAbsent = existingAttendance?.status == 'falta';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              child: Text(
                                student.name.substring(0, 1).toUpperCase(),
                                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student.name,
                                    style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  if (existingAttendance != null)
                                    Text(
                                      'Estado: ${existingAttendance.status.toUpperCase()}',
                                      style: GoogleFonts.inter(
                                          color: isPresent ? Colors.green : Colors.red,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold),
                                    )
                                  else
                                    Text(
                                      'Sin registrar hoy',
                                      style: GoogleFonts.inter(color: textMuted, fontSize: 12),
                                    ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.check_circle,
                                    size: 32,
                                    color: isPresent ? Colors.green : Colors.grey.withValues(alpha: 0.3),
                                  ),
                                  tooltip: 'Presente',
                                  onPressed: () async {
                                    if (isPresent) return;
                                    bool ok;
                                    if (existingAttendance == null) {
                                      ok = await provider.createAttendance(student.id, selectedSubject!.id, today, 'presente');
                                    } else {
                                      ok = await provider.updateAttendanceStatus(existingAttendance.id, 'presente');
                                    }
                                    if (context.mounted && !ok) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(provider.errorMessage ?? 'Error al guardar'), backgroundColor: Colors.redAccent),
                                      );
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.cancel,
                                    size: 32,
                                    color: isAbsent ? Colors.redAccent : Colors.grey.withValues(alpha: 0.3),
                                  ),
                                  tooltip: 'Falta',
                                  onPressed: () async {
                                    if (isAbsent) return;
                                    bool ok;
                                    if (existingAttendance == null) {
                                      ok = await provider.createAttendance(student.id, selectedSubject!.id, today, 'falta');
                                    } else {
                                      ok = await provider.updateAttendanceStatus(existingAttendance.id, 'falta');
                                    }
                                    if (context.mounted && !ok) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(provider.errorMessage ?? 'Error al guardar'), backgroundColor: Colors.redAccent),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
