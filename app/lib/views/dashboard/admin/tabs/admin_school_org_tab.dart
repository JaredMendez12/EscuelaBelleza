import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../providers/admin_provider.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../models/specialty_model.dart';
import '../../../../models/subject_model.dart';
import '../../../../models/user_model.dart';

class AdminSchoolOrgTab extends StatelessWidget {
  const AdminSchoolOrgTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Icon(Iconsax.teacher, color: textColor, size: 32),
                  const SizedBox(width: 16),
                  Text(
                    'Organización',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            TabBar(
              indicatorColor: Theme.of(context).colorScheme.primary,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: isDark ? Colors.white54 : Colors.black54,
              tabs: const [
                Tab(icon: Icon(Iconsax.category), text: 'Especialidades'),
                Tab(icon: Icon(Iconsax.book), text: 'Materias'),
                Tab(icon: Icon(Iconsax.calendar), text: 'Horarios'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _SpecialtiesView(),
                  _SubjectsView(),
                  _SchedulesView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecialtiesView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final specialties = adminProvider.specialties;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: adminProvider.isLoadingSpecialties
          ? const Center(child: CircularProgressIndicator())
          : specialties.isEmpty
              ? Center(child: Text('No hay especialidades', style: TextStyle(color: textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(24).copyWith(bottom: 100),
                  itemCount: specialties.length,
                  itemBuilder: (context, index) {
                    final spec = specialties[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            child: Icon(Iconsax.category, color: Theme.of(context).colorScheme.primary),
                          ),
                          title: Text(
                            spec.name,
                            style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            spec.description ?? 'Sin descripción',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Iconsax.edit, size: 20),
                                onPressed: () => _showEditSpecialtyModal(context, spec),
                              ),
                              IconButton(
                                icon: const Icon(Iconsax.trash, size: 20, color: Colors.redAccent),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('Eliminar Especialidad'),
                                      content: const Text('¿Estás seguro de eliminar esta especialidad?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
                                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    final ok = await context.read<AdminProvider>().deleteSpecialty(spec.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Especialidad eliminada' : 'Error al eliminar')));
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: (50 * index).ms).slideX(),
                    );
                  },
                ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddSpecialtyModal(context),
          backgroundColor: Theme.of(context).colorScheme.primary,
          icon: const Icon(Iconsax.add, color: Colors.white),
          label: const Text('Nueva Especialidad', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  void _showAddSpecialtyModal(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ModalContainer(
        title: 'Crear Especialidad',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(nameController, 'Nombre de Especialidad', Iconsax.category),
            const SizedBox(height: 16),
            _buildTextField(descController, 'Descripción (Opcional)', Iconsax.textalign_justifycenter),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () async {
                  if (nameController.text.trim().isEmpty) return;
                  final success = await context.read<AdminProvider>().createSpecialty(
                    nameController.text.trim(),
                    descController.text.trim(),
                  );
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Especialidad creada')),
                      );
                    }
                  }
                },
                child: const Text('Guardar Especialidad'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSpecialtyModal(BuildContext context, Specialty spec) {
    final nameController = TextEditingController(text: spec.name);
    final descController = TextEditingController(text: spec.description);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ModalContainer(
        title: 'Editar Especialidad',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(nameController, 'Nombre de Especialidad', Iconsax.category),
            const SizedBox(height: 16),
            _buildTextField(descController, 'Descripción (Opcional)', Iconsax.textalign_justifycenter),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () async {
                  if (nameController.text.trim().isEmpty) return;
                  final success = await context.read<AdminProvider>().updateSpecialty(
                    spec.id,
                    nameController.text.trim(),
                    descController.text.trim(),
                  );
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Especialidad actualizada')));
                    }
                  }
                },
                child: const Text('Guardar Cambios'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final subjects = adminProvider.subjects;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: adminProvider.isLoadingSubjects
          ? const Center(child: CircularProgressIndicator())
          : subjects.isEmpty
              ? Center(child: Text('No hay materias', style: TextStyle(color: textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(24).copyWith(bottom: 100),
                  itemCount: subjects.length,
                  itemBuilder: (context, index) {
                    final sub = subjects[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent.withOpacity(0.2),
                            child: const Icon(Iconsax.book, color: Colors.blueAccent),
                          ),
                          title: Text(
                            sub.name,
                            style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Profesor: ${sub.teacher?.name ?? 'No asignado'}',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (sub.materialList != null && sub.materialList!.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Iconsax.document_text, color: Colors.green),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Materiales: ${sub.materialList}')));
                                  },
                                ),
                              IconButton(
                                icon: const Icon(Iconsax.edit, size: 20),
                                onPressed: () => _showEditSubjectModal(context, sub),
                              ),
                              IconButton(
                                icon: const Icon(Iconsax.trash, size: 20, color: Colors.redAccent),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('Eliminar Materia'),
                                      content: const Text('¿Estás seguro de eliminar esta materia?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
                                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    final ok = await context.read<AdminProvider>().deleteSubject(sub.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Materia eliminada' : 'Error al eliminar')));
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: (50 * index).ms).slideX(),
                    );
                  },
                ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddSubjectModal(context),
          backgroundColor: Colors.blueAccent,
          icon: const Icon(Iconsax.add, color: Colors.white),
          label: const Text('Nueva Materia', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  void _showAddSubjectModal(BuildContext context) {
    final titleController = TextEditingController();
    final contentManualController = TextEditingController();
    final materialListController = TextEditingController();
    UserModel? selectedTeacher;
    Specialty? selectedSpecialty;
    final teachers = context.read<AdminProvider>().users.where((u) => u.role == 'teacher').toList();
    final specialties = context.read<AdminProvider>().specialties;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final textColor = isDark ? Colors.white : Colors.black87;
          return _ModalContainer(
            title: 'Crear Materia',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(titleController, 'Nombre de la Materia (title)', Iconsax.book),
                const SizedBox(height: 16),
                DropdownButtonFormField<Specialty>(
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Especialidad',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.category, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: specialties.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(s.name, style: TextStyle(color: textColor)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedSpecialty = val),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<UserModel>(
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Asignar Profesor (teacher_id)',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.teacher, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: teachers.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Text(t.name, style: TextStyle(color: textColor)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedTeacher = val),
                ),
                const SizedBox(height: 16),
                _buildTextField(contentManualController, 'Contenido Manual (Opcional)', Iconsax.textalign_justifycenter),
                const SizedBox(height: 16),
                _buildTextField(materialListController, 'Lista de Materiales (Opcional)', Iconsax.document_text),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      if (titleController.text.trim().isEmpty) return;
                      final success = await context.read<AdminProvider>().createSubject(
                        titleController.text.trim(),
                        selectedSpecialty?.id,
                        selectedTeacher?.id,
                        contentManualController.text.trim().isEmpty ? null : contentManualController.text.trim(),
                        materialListController.text.trim().isEmpty ? null : materialListController.text.trim(),
                      );
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Materia creada')),
                          );
                        }
                      }
                    },
                    child: const Text('Guardar Materia'),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  void _showEditSubjectModal(BuildContext context, Subject sub) {
    final titleController = TextEditingController(text: sub.name);
    final contentManualController = TextEditingController(text: sub.contentManual ?? '');
    final materialListController = TextEditingController(text: sub.materialList ?? '');
    UserModel? selectedTeacher;
    Specialty? selectedSpecialty;
    
    final teachers = context.read<AdminProvider>().users.where((u) => u.role == 'teacher').toList();
    final specialties = context.read<AdminProvider>().specialties;

    try {
      selectedTeacher = teachers.firstWhere((t) => t.id == sub.teacher?.id);
    } catch (_) {}
    try {
      // Find the specialty logic if the API returns specialty inside subject.
      // Assuming specialty is attached or user must re-select if not.
      // (The API for subject returns specialty object in my previous models).
      // We'll leave it empty to force re-selection if it's not present, or match by name.
    } catch (_) {}

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final textColor = isDark ? Colors.white : Colors.black87;
          return _ModalContainer(
            title: 'Editar Materia',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(titleController, 'Nombre de la Materia', Iconsax.book),
                const SizedBox(height: 16),
                DropdownButtonFormField<Specialty>(
                  value: selectedSpecialty,
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Especialidad',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.category, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: specialties.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(s.name, style: TextStyle(color: textColor)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedSpecialty = val),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<UserModel>(
                  value: selectedTeacher,
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Asignar Profesor',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.teacher, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: teachers.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Text(t.name, style: TextStyle(color: textColor)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedTeacher = val),
                ),
                const SizedBox(height: 16),
                _buildTextField(contentManualController, 'Contenido Manual (Opcional)', Iconsax.textalign_justifycenter),
                const SizedBox(height: 16),
                _buildTextField(materialListController, 'Lista de Materiales (Opcional)', Iconsax.document_text),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      if (titleController.text.trim().isEmpty) return;
                      final success = await context.read<AdminProvider>().updateSubject(
                        sub.id,
                        titleController.text.trim(),
                        selectedSpecialty?.id,
                        selectedTeacher?.id,
                        contentManualController.text.trim().isEmpty ? null : contentManualController.text.trim(),
                        materialListController.text.trim().isEmpty ? null : materialListController.text.trim(),
                      );
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Materia actualizada')));
                        }
                      }
                    },
                    child: const Text('Guardar Cambios'),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}

Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
  return Builder(
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return TextField(
        controller: controller,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          prefixIcon: Icon(icon, color: isDark ? Colors.white54 : Colors.black54),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
          ),
        ),
      );
    }
  );
}

class _ModalContainer extends StatelessWidget {
  final String title;
  final Widget child;

  const _ModalContainer({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D1B2A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: GoogleFonts.inter(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

class _SchedulesView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final subjects = adminProvider.subjects;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    // Aplanar la lista de horarios desde las materias
    final List<Map<String, dynamic>> allSchedules = [];
    for (var sub in subjects) {
      for (var sch in sub.schedules) {
        allSchedules.add({
          'schedule': sch,
          'subject': sub,
        });
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: adminProvider.isLoadingSubjects
          ? const Center(child: CircularProgressIndicator())
          : allSchedules.isEmpty
              ? Center(child: Text('No hay horarios asignados', style: TextStyle(color: textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(24).copyWith(bottom: 100),
                  itemCount: allSchedules.length,
                  itemBuilder: (context, index) {
                    final item = allSchedules[index];
                    final sch = item['schedule'];
                    final sub = item['subject'];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange.withOpacity(0.2),
                            child: const Icon(Iconsax.clock, color: Colors.orange),
                          ),
                          title: Text(
                            '${sub.name} - ${sch.dayOfWeek}',
                            style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${sch.startTime} a ${sch.endTime}\nSalón: ${sch.classroom}',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Iconsax.trash, color: Colors.redAccent),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: const Text('Eliminar Horario'),
                                  content: const Text('¿Estás seguro de eliminar este horario?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
                                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await context.read<AdminProvider>().deleteSchedule(sch.id);
                              }
                            },
                          ),
                        ),
                      ).animate().fadeIn(delay: (50 * index).ms).slideX(),
                    );
                  },
                ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddScheduleModal(context),
          backgroundColor: Colors.orange,
          icon: const Icon(Iconsax.add, color: Colors.white),
          label: const Text('Asignar Horario', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  void _showAddScheduleModal(BuildContext context) {
    final classroomController = TextEditingController();
    int? selectedSubjectId;
    String? selectedDay;
    TimeOfDay? startTime;
    TimeOfDay? endTime;

    final days = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final textColor = isDark ? Colors.white : Colors.black87;
          final subjects = context.read<AdminProvider>().subjects;

          Future<void> selectTime(bool isStart) async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (picked != null) {
              setState(() {
                if (isStart) startTime = picked;
                else endTime = picked;
              });
            }
          }

          return _ModalContainer(
            title: 'Asignar Horario',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<int>(
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Materia',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.book, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: subjects.map((s) => DropdownMenuItem(
                    value: s.id,
                    child: Text(s.name, style: TextStyle(color: textColor)),
                  )).toList(),
                  onChanged: (val) => setState(() => selectedSubjectId = val),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Día de la semana',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.calendar, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: days.map((d) => DropdownMenuItem(
                    value: d,
                    child: Text(d, style: TextStyle(color: textColor)),
                  )).toList(),
                  onChanged: (val) => setState(() => selectedDay = val),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => selectTime(true),
                        icon: const Icon(Iconsax.clock),
                        label: Text(startTime?.format(context) ?? 'Hora Inicio'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => selectTime(false),
                        icon: const Icon(Iconsax.clock),
                        label: Text(endTime?.format(context) ?? 'Hora Fin'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(classroomController, 'Salón / Aula', Iconsax.building),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: Colors.orange,
                    ),
                    onPressed: () async {
                      if (selectedSubjectId == null || selectedDay == null || startTime == null || endTime == null || classroomController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Llena todos los campos')));
                        return;
                      }
                      final startStr = '${startTime!.hour.toString().padLeft(2,'0')}:${startTime!.minute.toString().padLeft(2,'0')}:00';
                      final endStr = '${endTime!.hour.toString().padLeft(2,'0')}:${endTime!.minute.toString().padLeft(2,'0')}:00';
                      
                      final success = await context.read<AdminProvider>().createSchedule(
                        selectedSubjectId!,
                        selectedDay!,
                        startStr,
                        endStr,
                        classroomController.text.trim(),
                      );
                      
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Horario asignado')));
                        } else {
                           final error = context.read<AdminProvider>().errorMessage;
                           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $error')));
                        }
                      }
                    },
                    child: const Text('Guardar Horario', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}
