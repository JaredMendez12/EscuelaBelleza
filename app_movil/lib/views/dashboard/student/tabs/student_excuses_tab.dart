import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../providers/student_provider.dart';
import '../../../../widgets/glass_card.dart';

class StudentExcusesTab extends StatelessWidget {
  const StudentExcusesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 100),
          child: FloatingActionButton(
            onPressed: () => _showAddExcuseBottomSheet(context),
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Iconsax.document_upload, color: Colors.white, size: 28),
            ),
          ).animate().scale(delay: 500.ms),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'Justificantes',
                style: GoogleFonts.inter(
                  color: textColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ).animate().fadeIn().slideY(begin: -0.2),

            Expanded(
              child: provider.isLoadingExcuses
                  ? const Center(child: CircularProgressIndicator())
                  : provider.excuses.isEmpty
                      ? Center(
                          child: Text(
                            'No hay justificantes registrados',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: provider.excuses.length,
                          itemBuilder: (context, index) {
                            final excuse = provider.excuses[index];

                            Color statusColor;
                            if (excuse.status == 'aprobado') statusColor = Colors.green;
                            else if (excuse.status == 'pendiente') statusColor = Colors.amber;
                            else statusColor = Colors.redAccent;

                            return GlassCard(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        excuse.date,
                                        style: GoogleFonts.inter(
                                          color: textMuted,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: statusColor.withOpacity(0.5)),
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
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    excuse.reason,
                                    style: GoogleFonts.inter(
                                      color: textColor,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (excuse.filePath != null) ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Iconsax.link, color: Theme.of(context).colorScheme.primary, size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Archivo adjunto',
                                          style: GoogleFonts.inter(
                                            color: Theme.of(context).colorScheme.primary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.1);
                          },
                        ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _showAddExcuseBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AddExcuseForm(),
    );
  }
}

class _AddExcuseForm extends StatefulWidget {
  const _AddExcuseForm();

  @override
  State<_AddExcuseForm> createState() => _AddExcuseFormState();
}

class _AddExcuseFormState extends State<_AddExcuseForm> {
  final _reasonController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  void _submit() async {
    if (_reasonController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);
    
    final provider = context.read<StudentProvider>();
    final formattedDate = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
    
    final success = await provider.submitExcuse(
      _reasonController.text.trim(),
      formattedDate,
      null, 
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Justificante enviado', style: GoogleFonts.inter()),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al enviar justificante', style: GoogleFonts.inter()),
            backgroundColor: Colors.redAccent,
          ),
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
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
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
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: handleColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Nuevo Justificante',
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                TextField(
                  controller: _reasonController,
                  style: GoogleFonts.inter(color: textColor),
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Describe el motivo de la falta...',
                    hintStyle: GoogleFonts.inter(color: textMuted),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
                  ),
                ),
                const SizedBox(height: 24),

                GestureDetector(
                  onTap: () {
                    showCupertinoModalPopup(
                      context: context,
                      builder: (_) => Container(
                        height: 250,
                        color: Colors.white,
                        child: Column(
                          children: [
                            SizedBox(
                              height: 190,
                              child: CupertinoDatePicker(
                                initialDateTime: _selectedDate,
                                mode: CupertinoDatePickerMode.date,
                                onDateTimeChanged: (val) => setState(() => _selectedDate = val),
                              ),
                            ),
                            CupertinoButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('OK'),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: borderColor)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Fecha de inasistencia',
                          style: GoogleFonts.inter(color: textMuted, fontSize: 16),
                        ),
                        Row(
                          children: [
                            Text(
                              "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                              style: GoogleFonts.inter(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            Icon(Iconsax.calendar_1, color: textMuted, size: 20),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Enviar Justificante',
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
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
