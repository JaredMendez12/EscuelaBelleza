import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../dashboard/admin/admin_dashboard.dart';
import '../dashboard/student/student_dashboard.dart';
import '../dashboard/teacher/teacher_dashboard.dart';
import 'login_view.dart';

class RoleDispatcherScreen extends StatelessWidget {
  const RoleDispatcherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // Si está validando en storage, muestra un spinner completo
    if (authProvider.isLoading && authProvider.user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Si terminó de checar y no hay usuario, redirigir a Login
    if (authProvider.user == null) {
      return const LoginView();
    }

    // Ruta estricta basada en Rol (Dispatch)
    final role = authProvider.user!.role.toLowerCase();

    switch (role) {
      case 'admin':
        return const AdminDashboard();
      case 'teacher':
      case 'docente':
      case 'maestro':
        return const TeacherDashboard();
      case 'student':
      case 'alumno':
      case 'estudiante':
      default:
        // Por seguridad, el fallback es Student o si quieres, un ErrorScreen
        return const StudentDashboard();
    }
  }
}
