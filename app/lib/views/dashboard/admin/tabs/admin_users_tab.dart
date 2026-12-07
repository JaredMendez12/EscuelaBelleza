import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../providers/admin_provider.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../models/user_model.dart';
import '../../../../models/specialty_model.dart';

class AdminUsersTab extends StatelessWidget {
  const AdminUsersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return DefaultTabController(
      length: 2,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Icon(Iconsax.profile_2user, color: textColor, size: 32),
                  const SizedBox(width: 16),
                  Text(
                    'Comunidad Escolar',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontSize: 26,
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
                Tab(icon: Icon(Iconsax.user), text: 'Usuarios'),
                Tab(icon: Icon(Iconsax.clipboard_text), text: 'Inscripciones'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _UsersView(),
                  _EnrollmentsView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UsersView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final users = adminProvider.users;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: adminProvider.isLoadingUsers
          ? const Center(child: CircularProgressIndicator())
          : users.isEmpty
              ? Center(child: Text('No hay usuarios', style: TextStyle(color: textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(24).copyWith(bottom: 100),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final u = users[index];
                    final isStudent = u.role == 'student';
                    final roleColor = isStudent ? Colors.green : Colors.blueAccent;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: roleColor.withOpacity(0.2),
                            child: Icon(isStudent ? Iconsax.user : Iconsax.teacher, color: roleColor),
                          ),
                          title: Text(
                            u.name,
                            style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            u.email,
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Iconsax.edit, size: 20),
                                onPressed: () => _showEditUserModal(context, u),
                              ),
                              IconButton(
                                icon: const Icon(Iconsax.trash, size: 20, color: Colors.redAccent),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('Eliminar Usuario'),
                                      content: const Text('¿Estás seguro de eliminar este usuario?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
                                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    final ok = await context.read<AdminProvider>().deleteUser(u.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Usuario eliminado' : 'Error al eliminar')));
                                    }
                                  }
                                },
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: roleColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: roleColor.withOpacity(0.5)),
                                ),
                                child: Text(
                                  u.role.toUpperCase(),
                                  style: TextStyle(color: roleColor, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton.extended(
              heroTag: 'new-student-admin',
              onPressed: () => _showCreateStudentModal(context),
              backgroundColor: Colors.green,
              icon: const Icon(Iconsax.user_add, color: Colors.white),
              label: const Text('Nuevo Alumno', style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 8),
            FloatingActionButton.extended(
              heroTag: 'new-user-admin',
              onPressed: () => _showAddUserModal(context),
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: const Icon(Iconsax.profile_2user, color: Colors.white),
              label: const Text('Nuevo Usuario', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateStudentModal(BuildContext context) {
    _showAddUserModal(context, forcedRole: 'student', title: 'Crear Nuevo Alumno');
  }

  void _showAddUserModal(BuildContext context, {String? forcedRole, String title = 'Crear Usuario'}) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passController = TextEditingController();
    bool isSubmitting = false;
    String selectedRole = forcedRole ?? 'student';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return _ModalContainer(
            title: title,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  children: [
                    _buildTextField(nameController, 'Nombre Completo', Iconsax.user),
                    const SizedBox(height: 16),
                    _buildTextField(emailController, 'Correo Electrónico', Iconsax.sms),
                    const SizedBox(height: 16),
                    _buildTextField(passController, 'Contraseña', Iconsax.lock, obscure: true),
                  ],
                ),
                const SizedBox(height: 16),
                if (forcedRole == null)
                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                    decoration: InputDecoration(
                      labelText: 'Rol',
                      labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                      prefixIcon: Icon(Iconsax.security_user, color: isDark ? Colors.white54 : Colors.black54),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'student', child: Text('Alumno')),
                      DropdownMenuItem(value: 'teacher', child: Text('Profesor')),
                      DropdownMenuItem(value: 'admin', child: Text('Administrador')),
                    ],
                    onChanged: (val) => setState(() => selectedRole = val!),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: isDark ? Colors.white24 : Colors.black12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('Rol: Alumno', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () async {
                      if (nameController.text.trim().isEmpty ||
                          emailController.text.trim().isEmpty ||
                          passController.text.trim().length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Completa nombre, correo y contraseña (min 6).')),
                        );
                        return;
                      }
                      setState(() => isSubmitting = true);
                      final success = await context.read<AdminProvider>().registerUser(
                        nameController.text.trim(),
                        emailController.text.trim(),
                        passController.text.trim(),
                        selectedRole,
                      );
                      if (ctx.mounted) {
                        if (success) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Usuario creado con éxito')),
                          );
                        } else {
                          setState(() => isSubmitting = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.read<AdminProvider>().errorMessage ?? 'Error al crear usuario')),
                          );
                        }
                      }
                    },
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Registrar'),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  void _showEditUserModal(BuildContext context, UserModel user) {
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final passController = TextEditingController(); // Optional for editing
    bool isSubmitting = false;
    String selectedRole = user.role;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return _ModalContainer(
            title: 'Editar Usuario',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  children: [
                    _buildTextField(nameController, 'Nombre Completo', Iconsax.user),
                    const SizedBox(height: 16),
                    _buildTextField(emailController, 'Correo Electrónico', Iconsax.sms),
                    const SizedBox(height: 16),
                    _buildTextField(passController, 'Nueva Contraseña (opcional)', Iconsax.lock, obscure: true),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Rol',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.security_user, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'student', child: Text('Alumno')),
                    DropdownMenuItem(value: 'teacher', child: Text('Profesor')),
                    DropdownMenuItem(value: 'admin', child: Text('Administrador')),
                  ],
                  onChanged: (val) => setState(() => selectedRole = val!),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () async {
                      if (nameController.text.trim().isEmpty || emailController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Completa nombre y correo.')));
                        return;
                      }
                      setState(() => isSubmitting = true);
                      final success = await context.read<AdminProvider>().updateUser(
                        user.id,
                        nameController.text.trim(),
                        emailController.text.trim(),
                        selectedRole,
                        password: passController.text.trim().isEmpty ? null : passController.text.trim(),
                      );
                      if (ctx.mounted) {
                        if (success) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario actualizado')));
                        } else {
                          setState(() => isSubmitting = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.read<AdminProvider>().errorMessage ?? 'Error al actualizar usuario')),
                          );
                        }
                      }
                    },
                    child: isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Guardar Cambios'),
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

class _EnrollmentsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final enrollments = adminProvider.enrollments;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: adminProvider.isLoadingEnrollments
          ? const Center(child: CircularProgressIndicator())
          : enrollments.isEmpty
              ? Center(child: Text('No hay inscripciones', style: TextStyle(color: textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(24).copyWith(bottom: 100),
                  itemCount: enrollments.length,
                  itemBuilder: (context, index) {
                    final enr = enrollments[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.purpleAccent.withOpacity(0.2),
                            child: const Icon(Iconsax.clipboard_text, color: Colors.purpleAccent),
                          ),
                          title: Text(
                            enr.student?.name ?? 'Alumno Desconocido',
                            style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${enr.specialty?.name ?? enr.specialtyName} - ${enr.groupName}',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Iconsax.edit, size: 20),
                                onPressed: () => _showEditEnrollmentModal(context, enr),
                              ),
                              IconButton(
                                icon: const Icon(Iconsax.trash, size: 20, color: Colors.redAccent),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('Eliminar Inscripción'),
                                      content: const Text('¿Estás seguro de eliminar esta inscripción?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
                                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    final ok = await context.read<AdminProvider>().deleteEnrollment(enr.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Inscripción eliminada' : 'Error al eliminar')));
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
          onPressed: () => _showAddEnrollmentModal(context),
          backgroundColor: Colors.purpleAccent,
          icon: const Icon(Iconsax.add, color: Colors.white),
          label: const Text('Inscribir Alumno', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  void _showAddEnrollmentModal(BuildContext context) {
    UserModel? selectedStudent;
    Specialty? selectedSpecialty;
    final groupController = TextEditingController();

    final students = context.read<AdminProvider>().users.where((u) => u.role == 'student').toList();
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
            title: 'Nueva Inscripción',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<UserModel>(
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Seleccionar Alumno',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.user, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: students.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(s.name, style: TextStyle(color: textColor)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedStudent = val),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Specialty>(
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Seleccionar Especialidad',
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
                _buildTextField(groupController, 'Grupo (ej. Generación 1 A)', Iconsax.people),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      if (selectedStudent == null || selectedSpecialty == null) return;
                      final success = await context.read<AdminProvider>().createEnrollment(
                        selectedStudent!.id,
                        selectedSpecialty!.id,
                        groupController.text.trim(),
                      );
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Inscripción completada')),
                          );
                        }
                      }
                    },
                    child: const Text('Inscribir'),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  void _showEditEnrollmentModal(BuildContext context, dynamic enr) {
    UserModel? selectedStudent;
    Specialty? selectedSpecialty;
    final groupController = TextEditingController(text: enr.groupName);

    final students = context.read<AdminProvider>().users.where((u) => u.role == 'student').toList();
    final specialties = context.read<AdminProvider>().specialties;

    try {
      selectedStudent = students.firstWhere((s) => s.id == enr.userId);
    } catch (_) {}
    try {
      selectedSpecialty = specialties.firstWhere((s) => s.id == enr.specialtyId);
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
            title: 'Editar Inscripción',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<UserModel>(
                  value: selectedStudent,
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Seleccionar Alumno',
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    prefixIcon: Icon(Iconsax.user, color: isDark ? Colors.white54 : Colors.black54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
                    ),
                  ),
                  items: students.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(s.name, style: TextStyle(color: textColor)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedStudent = val),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Specialty>(
                  value: selectedSpecialty,
                  dropdownColor: isDark ? const Color(0xFF1B2A4A) : Colors.white,
                  decoration: InputDecoration(
                    labelText: 'Seleccionar Especialidad',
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
                _buildTextField(groupController, 'Grupo (ej. Generación 1 A)', Iconsax.people),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      if (selectedStudent == null || selectedSpecialty == null) return;
                      final success = await context.read<AdminProvider>().updateEnrollment(
                        enr.id,
                        selectedStudent!.id,
                        selectedSpecialty!.id,
                        groupController.text.trim(),
                      );
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inscripción actualizada')));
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

Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscure = false}) {
  return Builder(
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return TextField(
        controller: controller,
        obscureText: obscure,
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
