import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/cupertino.dart';

import '../../../../providers/auth_provider.dart';
import '../../../../providers/student_provider.dart';
import '../../../../providers/theme_provider.dart';
import '../../../../widgets/glass_card.dart';

class StudentHomeTab extends StatelessWidget {
  const StudentHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final studentProvider = context.watch<StudentProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final user = authProvider.user;

    final enrollment = studentProvider.enrollments.isNotEmpty 
        ? studentProvider.enrollments.first 
        : null;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola,',
                      style: GoogleFonts.inter(
                        color: textMuted,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      '${user?.name.split(' ').first ?? 'Alumno'} 👋',
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                      child: Text(
                        user?.name.isNotEmpty == true ? user!.name.substring(0, 1).toUpperCase() : 'A',
                        style: GoogleFonts.inter(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        themeProvider.isDarkMode
                            ? CupertinoIcons.moon_fill
                            : CupertinoIcons.sun_max_fill,
                      ),
                      onPressed: () => themeProvider.toggleTheme(),
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.logout, color: Colors.redAccent),
                      onPressed: () {
                        context.read<AuthProvider>().logout();
                      },
                    ),
                  ],
                ),
              ],
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
            
            const SizedBox(height: 32),
            
            if (studentProvider.isLoadingHome)
              const Center(child: CircularProgressIndicator())
            else if (enrollment != null) ...[
              GlassCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Iconsax.teacher,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Especialidad',
                            style: GoogleFonts.inter(color: textMuted, fontSize: 14),
                          ),
                          Text(
                            enrollment.specialtyName,
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Iconsax.people, color: textMuted),
                          const SizedBox(height: 8),
                          Text(
                            'Grupo',
                            style: GoogleFonts.inter(color: textMuted, fontSize: 12),
                          ),
                          Text(
                            enrollment.groupName,
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
            ] else
              GlassCard(
                child: Center(
                  child: Text(
                    'No hay inscripciones activas',
                    style: GoogleFonts.inter(color: textMuted),
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 32),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryChip(context, Iconsax.book, 'Materias', '${studentProvider.grades.length}'),
                _buildSummaryChip(context, Iconsax.wallet_3, 'Pagos', '${studentProvider.payments.where((p) => p.status == 'pendiente').length} pend.'),
                _buildSummaryChip(context, Iconsax.verify, 'Asistencia', '${_calculateAttendance(studentProvider.attendances)}%'),
              ],
            ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryChip(BuildContext context, IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;
    final chipBg = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04);
    final chipBorder = isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: chipBg,
            shape: BoxShape.circle,
            border: Border.all(color: chipBorder),
          ),
          child: Icon(icon, color: textMuted, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: textMuted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  int _calculateAttendance(List attendances) {
    if (attendances.isEmpty) return 100;
    final present = attendances.where((a) => a.status == 'presente' || a.status == 'justificado').length;
    return ((present / attendances.length) * 100).round();
  }
}
