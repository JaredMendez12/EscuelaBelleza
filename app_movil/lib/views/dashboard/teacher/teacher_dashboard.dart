import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/teacher_provider.dart';
import 'tabs/teacher_attendance_tab.dart';
import 'tabs/teacher_classes_tab.dart';
import 'tabs/teacher_excuses_tab.dart';
import 'tabs/teacher_grades_tab.dart';
import 'tabs/teacher_schedule_tab.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    TeacherClassesTab(),
    TeacherAttendanceTab(),
    TeacherGradesTab(),
    TeacherExcusesTab(),
    TeacherScheduleTab(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final teacherId = context.read<AuthProvider>().user?.id;
      if (teacherId != null) {
        context.read<TeacherProvider>().fetchInitialData(teacherId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final userName = authProvider.user?.name ?? 'Docente';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal Docente'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.isDarkMode ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill),
            onPressed: () {
              themeProvider.toggleTheme();
            },
          )
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(userName),
              accountEmail: Text(authProvider.user?.email ?? ''),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.school),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('Modo Oscuro'),
              trailing: Switch(
                value: themeProvider.isDarkMode,
                onChanged: (_) => themeProvider.toggleTheme(),
              ),
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.red),
              title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
              onTap: () {
                authProvider.logout();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (idx) => setState(() => _currentIndex = idx),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.class_), label: 'Mis Clases'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Asistencia'),
          BottomNavigationBarItem(icon: Icon(Icons.grade), label: 'Calificar'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_turned_in), label: 'Justificantes'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Mi Horario'),
        ],
      ),
    );
  }
}
