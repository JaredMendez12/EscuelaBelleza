import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../../../providers/student_provider.dart';
import '../../../../widgets/glass_card.dart';

class StudentAcademicTab extends StatefulWidget {
  const StudentAcademicTab({super.key});

  @override
  State<StudentAcademicTab> createState() => _StudentAcademicTabState();
}

class _StudentAcademicTabState extends State<StudentAcademicTab> {
  int _selectedTab = 0; // 0 = Horario, 1 = Calificaciones, 2 = Asistencias

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Tab Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GlassCard(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(child: _buildTabButton('Horario', 0, isDark)),
                  Expanded(child: _buildTabButton('Calif.', 1, isDark)),
                  Expanded(child: _buildTabButton('Asistencias', 2, isDark)),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: -0.2),

          const SizedBox(height: 16),

          Expanded(
            child: provider.isLoadingAcademic
                ? const Center(child: CircularProgressIndicator())
                : _buildContentForTab(provider, textColor, textMuted, isDark),
          ),
          const SizedBox(height: 100), // Space for bottom nav
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index, bool isDark) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary.withOpacity(0.3) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: GoogleFonts.inter(
            color: isSelected
                ? (isDark ? Colors.white : Colors.black87)
                : (isDark ? Colors.white54 : Colors.black54),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildGrades(StudentProvider provider, Color textColor, Color textMuted) {
    if (provider.grades.isEmpty) {
      return Center(
        child: Text(
          'No hay calificaciones registradas',
          style: GoogleFonts.inter(color: textMuted),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: provider.grades.length,
      itemBuilder: (context, index) {
        final grade = provider.grades[index];
        final color = grade.score >= 8 ? Colors.green : (grade.score >= 6 ? Colors.amber : Colors.red);

        return GlassCard(
          margin: const EdgeInsets.only(bottom: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  grade.subject?.name ?? 'Materia',
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: color),
                ),
                child: Text(
                  grade.score.toStringAsFixed(1),
                  style: GoogleFonts.inter(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
      },
    );
  }

  Widget _buildAttendance(StudentProvider provider, Color textColor, bool isDark) {
    int total = provider.attendances.length;
    int present = provider.attendances.where((a) => a.status == 'presente' || a.status == 'justificado').length;
    double percentage = total == 0 ? 1.0 : present / total;

    return Column(
      children: [
        const SizedBox(height: 20),
        CircularPercentIndicator(
          radius: 80.0,
          lineWidth: 12.0,
          animation: true,
          percent: percentage,
          center: Text(
            "${(percentage * 100).round()}%",
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 28.0,
              color: textColor,
            ),
          ),
          circularStrokeCap: CircularStrokeCap.round,
          progressColor: percentage >= 0.8 ? Colors.green : Colors.amber,
          backgroundColor: isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.grey.shade300,
        ).animate().scale(delay: 200.ms),
        const SizedBox(height: 30),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            itemCount: provider.attendances.length,
            itemBuilder: (context, index) {
              final att = provider.attendances[index];
              Color color;
              if (att.status == 'presente') {
                color = Colors.green;
              } else if (att.status == 'falta') {
                color = Colors.redAccent;
              } else if (att.status == 'retardo') {
                color = Colors.amber;
              } else {
                color = Colors.blue;
              }

              return GlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      att.date,
                      style: GoogleFonts.inter(color: textColor),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        att.status.toUpperCase(),
                        style: GoogleFonts.inter(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContentForTab(StudentProvider provider, Color textColor, Color textMuted, bool isDark) {
    if (_selectedTab == 0) return _buildSchedules(provider, textColor, textMuted);
    if (_selectedTab == 1) return _buildGrades(provider, textColor, textMuted);
    return _buildAttendance(provider, textColor, isDark);
  }

  Widget _buildSchedules(StudentProvider provider, Color textColor, Color textMuted) {
    final List<Map<String, dynamic>> schedules = [];
    for (var subject in provider.subjects) {
      for (var schedule in subject.schedules) {
        schedules.add({'subject': subject, 'schedule': schedule});
      }
    }

    if (schedules.isEmpty) {
      return Center(
        child: Text(
          'No tienes horarios asignados aún',
          style: GoogleFonts.inter(color: textMuted),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      itemCount: schedules.length,
      itemBuilder: (context, index) {
        final item = schedules[index];
        final subject = item['subject'];
        final sch = item['schedule'];

        return GlassCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withOpacity(0.2),
              child: const Icon(Icons.calendar_today, color: Colors.blue),
            ),
            title: Text(
              subject.name,
              style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${sch.dayOfWeek} de ${sch.startTime} a ${sch.endTime}\nSalón: ${sch.classroom}',
              style: GoogleFonts.inter(color: textMuted),
            ),
          ),
        ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
      },
    );
  }
}
