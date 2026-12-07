import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import 'admin_grades_tab.dart';
import 'admin_excuses_tab.dart';
import 'admin_attendances_tab.dart';

class AdminAcademicSupervisionTab extends StatelessWidget {
  const AdminAcademicSupervisionTab({super.key});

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
                  Icon(Iconsax.task_square, color: textColor, size: 32),
                  const SizedBox(width: 16),
                  Text(
                    'Supervisión',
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
                Tab(icon: Icon(Iconsax.chart_2), text: 'Calificaciones'),
                Tab(icon: Icon(Iconsax.verify), text: 'Asistencias'),
                Tab(icon: Icon(Iconsax.document_text), text: 'Justificantes'),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  AdminGradesTab(hideTitle: true),
                  AdminAttendancesTab(),
                  AdminExcusesTab(hideTitle: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
