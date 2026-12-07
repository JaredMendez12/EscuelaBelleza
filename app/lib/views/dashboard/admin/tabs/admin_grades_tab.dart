import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../providers/admin_provider.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../models/grade_model.dart';
import '../../../../models/user_model.dart';
import '../../../../models/subject_model.dart';

class AdminGradesTab extends StatefulWidget {
  final bool hideTitle;
  const AdminGradesTab({super.key, this.hideTitle = false});

  @override
  State<AdminGradesTab> createState() => _AdminGradesTabState();
}

class _AdminGradesTabState extends State<AdminGradesTab> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;
    final hintColor = isDark ? Colors.white38 : Colors.black38;
    final searchFill = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.04);

    final filteredGrades = provider.grades.where((g) {
      final studentName = g.student?.name.toLowerCase() ?? '';
      final subjectName = g.subject?.name.toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return studentName.contains(query) || subjectName.contains(query);
    }).toList();

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 100),
          child: FloatingActionButton(
            onPressed: () => _showGradeForm(context, null),
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Iconsax.add, color: Colors.white, size: 28),
            ),
          ).animate().scale(delay: 500.ms),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.hideTitle)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calificaciones',
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: GoogleFonts.inter(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Buscar alumno o materia...',
                        hintStyle: GoogleFonts.inter(color: hintColor),
                        prefixIcon: Icon(Iconsax.search_normal, color: textMuted),
                        filled: true,
                        fillColor: searchFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: -0.2)
            else
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.inter(color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Buscar alumno o materia...',
                    hintStyle: GoogleFonts.inter(color: hintColor),
                    prefixIcon: Icon(Iconsax.search_normal, color: textMuted),
                    filled: true,
                    fillColor: searchFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

            Expanded(
              child: provider.isLoadingGrades
                  ? const Center(child: CircularProgressIndicator())
                  : filteredGrades.isEmpty
                      ? Center(
                          child: Text(
                            'No se encontraron calificaciones',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: filteredGrades.length,
                          itemBuilder: (context, index) {
                            final grade = filteredGrades[index];
                            final scoreColor = grade.score >= 8
                                ? Colors.green
                                : (grade.score >= 6 ? Colors.amber : Colors.redAccent);
                            final initial = grade.student?.name
                                    .substring(0, 1)
                                    .toUpperCase() ??
                                'A';

                            return Dismissible(
                              key: Key(grade.id.toString()),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Iconsax.trash, color: Colors.white),
                              ),
                              confirmDismiss: (_) async => showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text('Eliminar Calificación',
                                      style: TextStyle(
                                          color: isDark ? Colors.white : Colors.black87)),
                                  content: Text(
                                      '¿Estás seguro de eliminar esta calificación?',
                                      style: TextStyle(
                                          color: isDark ? Colors.white70 : Colors.black54)),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('Cancelar')),
                                    TextButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: const Text('Eliminar',
                                            style: TextStyle(color: Colors.redAccent))),
                                  ],
                                ),
                              ),
                              onDismissed: (_) async {
                                await provider.deleteGrade(grade.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Calificación eliminada'),
                                        backgroundColor: Colors.redAccent),
                                  );
                                }
                              },
                              child: GestureDetector(
                                onTap: () => _showGradeForm(context, grade),
                                child: GlassCard(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(alpha: 0.15),
                                        child: Text(
                                          initial,
                                          style: GoogleFonts.inter(
                                            color: Theme.of(context).colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              grade.student?.name ?? 'Alumno Desconocido',
                                              style: GoogleFonts.inter(
                                                color: textColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              grade.subject?.name ?? 'Materia',
                                              style: GoogleFonts.inter(
                                                  color: textMuted, fontSize: 14),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: scoreColor.withValues(alpha: 0.15),
                                          shape: BoxShape.circle,
                                          border: Border.all(color: scoreColor),
                                        ),
                                        child: Text(
                                          grade.score.toStringAsFixed(1),
                                          style: GoogleFonts.inter(
                                            color: scoreColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
                          },
                        ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _showGradeForm(BuildContext context, Grade? grade) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _GradeForm(grade: grade),
    );
  }
}

// ─────────────────────────────────────────────
// Formulario con Dropdowns en lugar de IDs manuales
// ─────────────────────────────────────────────
class _GradeForm extends StatefulWidget {
  final Grade? grade;
  const _GradeForm({this.grade});

  @override
  State<_GradeForm> createState() => _GradeFormState();
}

class _GradeFormState extends State<_GradeForm> {
  late TextEditingController _scoreController;
  int? _selectedStudentId;
  int? _selectedSubjectId;
  String _selectedType = 'teorica';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scoreController =
        TextEditingController(text: widget.grade?.score.toStringAsFixed(1) ?? '');
    _selectedStudentId = widget.grade?.student?.id;
    _selectedSubjectId = widget.grade?.subject?.id;
    _selectedType = widget.grade?.type ?? 'teorica';
  }

  @override
  void dispose() {
    _scoreController.dispose();
    super.dispose();
  }

  void _submit() async {
    final score = double.tryParse(_scoreController.text);
    if (score == null || score < 0 || score > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Ingresa una calificación válida (0-10)'),
            backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    setState(() => _isLoading = true);
    final provider = context.read<AdminProvider>();
    bool success;

    if (widget.grade == null) {
      if (_selectedStudentId == null || _selectedSubjectId == null) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Selecciona alumno y materia'),
              backgroundColor: Colors.orangeAccent),
        );
        return;
      }
      success = await provider.createGrade(
          _selectedStudentId!, _selectedSubjectId!, score, _selectedType);
    } else {
      success = await provider.updateGrade(widget.grade!.id, score, _selectedType);
    }

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Calificación guardada'),
              backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(provider.errorMessage ?? 'Error al guardar'),
              backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.grade != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0D1B2A) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final labelColor = isDark ? Colors.white70 : Colors.black54;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.12);
    final dropdownBg = isDark ? const Color(0xFF1B2A4A) : Colors.white;
    final primary = Theme.of(context).colorScheme.primary;

    final adminProvider = context.read<AdminProvider>();
    final students =
        adminProvider.users.where((u) => u.role == 'student').toList();
    final subjects = adminProvider.subjects;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border(
            top: BorderSide(color: borderColor, width: 1),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isEditing ? 'Editar Calificación' : 'Nueva Calificación',
              style: GoogleFonts.inter(
                  color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // ── Dropdown Alumno (solo en creación) ──────────────────────
            if (!isEditing) ...[
              DropdownButtonFormField<int>(
                value: _selectedStudentId,
                dropdownColor: dropdownBg,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Alumno',
                  labelStyle: TextStyle(color: labelColor),
                  prefixIcon: Icon(Icons.person, color: labelColor),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: primary),
                  ),
                ),
                hint: Text('Seleccionar alumno',
                    style: TextStyle(color: labelColor)),
                items: students
                    .map((s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text(s.name,
                              style: TextStyle(color: textColor)),
                        ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedStudentId = val),
              ),
              const SizedBox(height: 16),

              // ── Dropdown Materia ─────────────────────────────────────
              DropdownButtonFormField<int>(
                value: _selectedSubjectId,
                dropdownColor: dropdownBg,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Materia',
                  labelStyle: TextStyle(color: labelColor),
                  prefixIcon: Icon(Icons.book, color: labelColor),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: primary),
                  ),
                ),
                hint: Text('Seleccionar materia',
                    style: TextStyle(color: labelColor)),
                items: subjects
                    .map((s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text(s.name,
                              style: TextStyle(color: textColor)),
                        ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedSubjectId = val),
              ),
              const SizedBox(height: 16),
            ],

            // ── Calificación ─────────────────────────────────────────────
            TextField(
              controller: _scoreController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: 'Calificación (0–10)',
                labelStyle: TextStyle(color: labelColor),
                enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: borderColor)),
                focusedBorder:
                    UnderlineInputBorder(borderSide: BorderSide(color: primary)),
              ),
            ),

            // ── Tipo ───────────────────────────────────
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedType,
              dropdownColor: dropdownBg,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: 'Tipo',
                labelStyle: TextStyle(color: labelColor),
                enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: borderColor)),
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: primary)),
              ),
              items: [
                DropdownMenuItem(
                    value: 'teorica',
                    child: Text('Teórica',
                        style: TextStyle(color: textColor))),
                DropdownMenuItem(
                    value: 'practica',
                    child: Text('Práctica',
                        style: TextStyle(color: textColor))),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('Guardar',
                        style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
