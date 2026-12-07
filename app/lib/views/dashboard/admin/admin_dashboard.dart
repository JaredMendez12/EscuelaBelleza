import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import 'tabs/admin_home_tab.dart';
import 'tabs/admin_school_org_tab.dart';
import 'tabs/admin_users_tab.dart';
import 'tabs/admin_finance_tab.dart';
import 'tabs/admin_academic_supervision_tab.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    AdminHomeTab(),
    AdminSchoolOrgTab(),
    AdminUsersTab(),
    AdminFinanceTab(),
    AdminAcademicSupervisionTab(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AdminProvider>();
      provider.fetchGrades();
      provider.fetchPayments();
      provider.fetchExcuses();
      provider.fetchUsers();
      provider.fetchSpecialties();
      provider.fetchSubjects();
      provider.fetchEnrollments();
      provider.fetchAttendances();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final role = context.watch<AuthProvider>().user?.role.toLowerCase();

    if (role != 'admin') {
      return const Scaffold(
        body: Center(
          child: Text('No tienes permisos para acceder a este modulo.'),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark 
              ? [const Color(0xFF0D1B2A), const Color(0xFF1B2A4A), const Color(0xFF0D1B2A)]
              : [Colors.grey.shade100, Colors.white, Colors.grey.shade200],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: _tabs[_currentIndex],
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.15) : Colors.white.withOpacity(0.8),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(0, Iconsax.home_2, Iconsax.home_25, 'Inicio', isDark),
                      _buildNavItem(1, Iconsax.teacher, Iconsax.teacher5, 'Escuela', isDark),
                      _buildNavItem(2, Iconsax.profile_2user, Iconsax.profile_2user5, 'Usuarios', isDark),
                      _buildNavItem(3, Iconsax.wallet_2, Iconsax.wallet_25, 'Finanzas', isDark),
                      _buildNavItem(4, Iconsax.task_square, Iconsax.task_square5, 'Académico', isDark),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label, bool isDark) {
    final isActive = _currentIndex == index;
    final color = isActive ? Theme.of(context).colorScheme.primary : (isDark ? Colors.white.withOpacity(0.5) : Colors.black45);

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? activeIcon : icon,
            color: color,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
