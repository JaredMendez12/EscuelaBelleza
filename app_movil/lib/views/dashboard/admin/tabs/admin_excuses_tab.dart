import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../providers/admin_provider.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../models/excuse_model.dart';

class AdminExcusesTab extends StatelessWidget {
  final bool hideTitle;
  const AdminExcusesTab({super.key, this.hideTitle = false});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    final sortedExcuses = List<Excuse>.from(provider.excuses)
      ..sort((a, b) {
        if (a.status == 'pendiente' && b.status != 'pendiente') return -1;
        if (a.status != 'pendiente' && b.status == 'pendiente') return 1;
        return 0;
      });

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!hideTitle)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bandeja de Justificantes',
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${provider.excuses.where((e) => e.status == 'pendiente').length} pendientes de revisión',
                      style: GoogleFonts.inter(color: textMuted),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: -0.2)
            else
              const SizedBox(height: 24),

            Expanded(
              child: provider.isLoadingExcuses
                  ? const Center(child: CircularProgressIndicator())
                  : sortedExcuses.isEmpty
                      ? Center(
                          child: Text(
                            'La bandeja está vacía',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: sortedExcuses.length,
                          itemBuilder: (context, index) {
                            final excuse = sortedExcuses[index];
                            final isPending = excuse.status == 'pendiente';

                            Color statusColor;
                            if (excuse.status == 'aprobado') {
                              statusColor = Colors.green;
                            } else if (isPending) {
                              statusColor = Colors.orangeAccent;
                            } else {
                              statusColor = Colors.redAccent;
                            }

                            return GlassCard(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                                            child: Text(
                                              excuse.student?.name.substring(0, 1).toUpperCase() ?? 'A',
                                              style: GoogleFonts.inter(
                                                color: Theme.of(context).colorScheme.primary,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            excuse.student?.name ?? 'Alumno Desconocido',
                                            style: GoogleFonts.inter(
                                              color: textColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                                            ),
                                            child: Text(
                                              excuse.status.toUpperCase(),
                                              style: GoogleFonts.inter(
                                                color: statusColor,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Iconsax.trash, size: 18, color: Colors.redAccent),
                                            onPressed: () async {
                                              final ok = await context.read<AdminProvider>().deleteExcuse(excuse.id);
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text(ok ? 'Justificante eliminado' : 'No se pudo eliminar')),
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Fecha de falta: ${excuse.date}',
                                    style: GoogleFonts.inter(color: textMuted, fontSize: 12),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    excuse.reason,
                                    style: GoogleFonts.inter(color: textColor, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  if (isPending) ...[
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () async {
                                              final ok = await context.read<AdminProvider>().updateExcuseStatus(excuse.id, 'rechazado');
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Rechazado' : 'Error')));
                                              }
                                            },
                                            icon: const Icon(Icons.close),
                                            label: Text('Rechazar', style: GoogleFonts.inter()),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.redAccent.withValues(alpha: 0.15),
                                              foregroundColor: Colors.redAccent,
                                              elevation: 0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () async {
                                              final ok = await context.read<AdminProvider>().updateExcuseStatus(excuse.id, 'aprobado');
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Aprobado' : 'Error')));
                                              }
                                            },
                                            icon: const Icon(Icons.check),
                                            label: Text('Aprobar', style: GoogleFonts.inter()),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green.withValues(alpha: 0.15),
                                              foregroundColor: Colors.green,
                                              elevation: 0,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ]
                                ],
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

  void _showReviewDialog(BuildContext context, Excuse excuse, AdminProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ReviewExcuseForm(excuse: excuse),
    );
  }
}

class _ReviewExcuseForm extends StatefulWidget {
  final Excuse excuse;
  const _ReviewExcuseForm({required this.excuse});

  @override
  State<_ReviewExcuseForm> createState() => _ReviewExcuseFormState();
}

class _ReviewExcuseFormState extends State<_ReviewExcuseForm> {
  final _commentController = TextEditingController();
  bool _isLoading = false;

  void _submit(String status) async {
    setState(() => _isLoading = true);
    final provider = context.read<AdminProvider>();

    final success = await provider.updateExcuseStatus(widget.excuse.id, status);

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Justificante $status'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'Error al actualizar'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;
    final bgColor = isDark ? const Color(0xFF1B2A4A).withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.95);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.1);
    final handleColor = isDark ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.2);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: bgColor,
              border: Border(top: BorderSide(color: borderColor, width: 1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: handleColor, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Revisar Justificante',
                  style: GoogleFonts.inter(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                Text('Alumno: ${widget.excuse.student?.name ?? 'Desconocido'}', style: GoogleFonts.inter(color: textColor)),
                Text('Motivo: ${widget.excuse.reason}', style: GoogleFonts.inter(color: textMuted)),
                const SizedBox(height: 24),

                TextField(
                  controller: _commentController,
                  style: GoogleFonts.inter(color: textColor),
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Comentario (opcional)',
                    labelStyle: GoogleFonts.inter(color: textMuted),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
                  ),
                ),
                const SizedBox(height: 32),

                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _submit('rechazado'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent.withValues(alpha: 0.15),
                            foregroundColor: Colors.redAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text('Rechazar', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _submit('aprobado'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text('Aprobar', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
