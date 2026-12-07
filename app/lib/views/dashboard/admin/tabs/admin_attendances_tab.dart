import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../providers/admin_provider.dart';
import '../../../../widgets/glass_card.dart';

class AdminAttendancesTab extends StatelessWidget {
  const AdminAttendancesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final attendances = adminProvider.attendances;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: adminProvider.isLoadingAttendances
          ? const Center(child: CircularProgressIndicator())
          : attendances.isEmpty
              ? Center(child: Text('No hay asistencias registradas', style: TextStyle(color: textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(24).copyWith(bottom: 100),
                  itemCount: attendances.length,
                  itemBuilder: (context, index) {
                    final att = attendances[index];
                    Color statusColor;
                    IconData statusIcon;

                    switch (att.status) {
                      case 'presente':
                        statusColor = Colors.green;
                        statusIcon = Iconsax.verify;
                        break;
                      case 'falta':
                        statusColor = Colors.redAccent;
                        statusIcon = Iconsax.close_circle;
                        break;
                      case 'retardo':
                        statusColor = Colors.orangeAccent;
                        statusIcon = Iconsax.clock;
                        break;
                      case 'justificado':
                        statusColor = Colors.blueAccent;
                        statusIcon = Iconsax.document_text;
                        break;
                      default:
                        statusColor = Colors.grey;
                        statusIcon = Iconsax.info_circle;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: statusColor.withOpacity(0.2),
                            child: Icon(statusIcon, color: statusColor),
                          ),
                          title: Text(
                            att.student?.name ?? 'Alumno Desconocido',
                            style: GoogleFonts.inter(color: textColor, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Fecha: ${att.date}\nMateria: ${att.subject?.name ?? 'General'}',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.check_circle, color: att.status == 'presente' ? Colors.green : Colors.grey),
                                tooltip: 'Presente',
                                onPressed: () async {
                                  if (att.status == 'presente') return;
                                  final ok = await context.read<AdminProvider>().updateAttendanceStatus(att.id, 'presente');
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Actualizado: Presente' : 'Error')));
                                  }
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.cancel, color: att.status == 'falta' ? Colors.red : Colors.grey),
                                tooltip: 'Falta',
                                onPressed: () async {
                                  if (att.status == 'falta') return;
                                  final ok = await context.read<AdminProvider>().updateAttendanceStatus(att.id, 'falta');
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Actualizado: Falta' : 'Error')));
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Iconsax.trash, color: Colors.redAccent),
                                tooltip: 'Eliminar',
                                onPressed: () async {
                                  final ok = await context.read<AdminProvider>().deleteAttendance(att.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Eliminado' : 'Error')));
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
    );
  }
}
