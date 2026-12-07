import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../providers/admin_provider.dart';
import '../../../../widgets/glass_card.dart';
import '../../../../models/payment_model.dart';

class AdminFinanceTab extends StatefulWidget {
  const AdminFinanceTab({super.key});

  @override
  State<AdminFinanceTab> createState() => _AdminFinanceTabState();
}

class _AdminFinanceTabState extends State<AdminFinanceTab> {
  String _filterStatus = 'todos'; // todos, pendiente, validado, rechazado

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    
    final filteredPayments = provider.payments.where((p) {
      if (_filterStatus == 'todos') return true;
      return p.status == _filterStatus;
    }).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 100),
          child: FloatingActionButton(
            onPressed: () => _showPaymentForm(context),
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
              child: const Icon(Iconsax.add, color: Colors.white, size: 28),
            ),
          ).animate().scale(delay: 500.ms),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pagos',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('Todos', 'todos', isDark),
                        const SizedBox(width: 8),
                        _buildFilterChip('Pendientes', 'pendiente', isDark),
                        const SizedBox(width: 8),
                        _buildFilterChip('Validados', 'validado', isDark),
                        const SizedBox(width: 8),
                        _buildFilterChip('Rechazados', 'rechazado', isDark),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.2),

            Expanded(
              child: provider.isLoadingPayments
                  ? const Center(child: CircularProgressIndicator())
                  : filteredPayments.isEmpty
                      ? Center(
                          child: Text(
                            'No se encontraron pagos',
                            style: GoogleFonts.inter(color: textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: filteredPayments.length,
                          itemBuilder: (context, index) {
                            final payment = filteredPayments[index];
                            final statusColor = payment.status == 'validado' ? Colors.green : (payment.status == 'pendiente' ? Colors.amber : Colors.redAccent);

                            return GestureDetector(
                              onTap: () => _showUpdateStatusDialog(context, payment, provider),
                              child: GlassCard(
                                margin: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          payment.student?.name ?? 'Alumno Desconocido',
                                          style: GoogleFonts.inter(
                                            color: textColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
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
                                            payment.status.toUpperCase(),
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
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          payment.concept,
                                          style: GoogleFonts.inter(color: textMuted, fontSize: 14),
                                        ),
                                        Text(
                                          '\$${payment.amount.toStringAsFixed(2)}',
                                          style: GoogleFonts.inter(
                                            color: textColor,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      payment.date,
                                      style: GoogleFonts.inter(color: textMuted, fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (payment.status != 'rechazado')
                                          IconButton(
                                            onPressed: () async {
                                              await provider.updatePaymentStatus(payment.id, 'rechazado');
                                            },
                                            icon: const Icon(Icons.close, color: Colors.redAccent),
                                            tooltip: 'Rechazar',
                                          ),
                                        if (payment.status != 'validado')
                                          IconButton(
                                            onPressed: () async {
                                              await provider.updatePaymentStatus(payment.id, 'validado');
                                            },
                                            icon: const Icon(Icons.check, color: Colors.green),
                                            tooltip: 'Validar',
                                          ),
                                        IconButton(
                                          onPressed: () => _showPaymentForm(context, payment),
                                          icon: const Icon(Iconsax.edit, color: Colors.blueAccent),
                                          tooltip: 'Editar',
                                        ),
                                        IconButton(
                                          onPressed: () => _confirmDelete(context, payment, provider),
                                          icon: const Icon(Iconsax.trash, color: Colors.redAccent),
                                          tooltip: 'Eliminar',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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

  Widget _buildFilterChip(String label, String value, bool isDark) {
    final isSelected = _filterStatus == value;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white54 : Colors.black54;

    return GestureDetector(
      onTap: () => setState(() => _filterStatus = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary.withOpacity(0.3) : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Theme.of(context).colorScheme.primary : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1))),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? textColor : textMuted,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  void _showUpdateStatusDialog(BuildContext context, Payment payment, AdminProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Actualizar Estado', style: GoogleFonts.inter()),
        content: Text('¿Cambiar el estado del pago de \$${payment.amount}?', style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          if (payment.status != 'validado')
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await provider.updatePaymentStatus(payment.id, 'validado');
              },
              child: const Text('Validar', style: TextStyle(color: Colors.green)),
            ),
          if (payment.status != 'rechazado')
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await provider.updatePaymentStatus(payment.id, 'rechazado');
              },
              child: const Text('Rechazar', style: TextStyle(color: Colors.redAccent)),
            ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Payment payment, AdminProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar pago'),
        content: Text('¿Eliminar pago de \$${payment.amount.toStringAsFixed(2)}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await provider.deletePayment(payment.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Pago eliminado' : (provider.errorMessage ?? 'No se pudo eliminar')),
          backgroundColor: ok ? Colors.green : Colors.redAccent,
        ),
      );
    }
  }

  void _showPaymentForm(BuildContext context, [Payment? payment]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PaymentForm(payment: payment),
    );
  }
}

class _PaymentForm extends StatefulWidget {
  final Payment? payment;
  const _PaymentForm({this.payment});

  @override
  State<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<_PaymentForm> {
  int? _selectedStudentId;
  final _amountController = TextEditingController();
  final _conceptController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _status = 'pendiente';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.payment != null) {
      _selectedStudentId = widget.payment!.userId;
      _amountController.text = widget.payment!.amount.toString();
      _conceptController.text = widget.payment!.concept;
      _status = widget.payment!.status;
      try {
        _selectedDate = DateTime.parse(widget.payment!.date);
      } catch (_) {}
    }
  }

  void _submit() async {
    final amount = double.tryParse(_amountController.text);
    final concept = _conceptController.text.trim();

    if (_selectedStudentId == null || amount == null || concept.isEmpty) return;

    setState(() => _isLoading = true);
    final provider = context.read<AdminProvider>();
    final formattedDate = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";

    final success = widget.payment == null
        ? await provider.createPayment(_selectedStudentId!, amount, formattedDate, _status, concept)
        : await provider.updatePayment(widget.payment!.id, amount, formattedDate, _status, concept);

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pago registrado exitosamente'), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage ?? 'Error al guardar'), backgroundColor: Colors.redAccent),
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

    final provider = context.watch<AdminProvider>();
    final students = provider.users.where((u) => u.role == 'student').toList();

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
                  'Registrar Nuevo Pago',
                  style: GoogleFonts.inter(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                provider.isLoadingUsers
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<int>(
                        value: _selectedStudentId,
                        decoration: InputDecoration(
                          labelText: 'Alumno',
                          labelStyle: GoogleFonts.inter(color: textMuted),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
                        ),
                        style: GoogleFonts.inter(color: textColor),
                        items: students.map((s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text(s.name, style: TextStyle(color: textColor)),
                        )).toList(),
                        onChanged: widget.payment == null 
                            ? (val) => setState(() => _selectedStudentId = val)
                            : null, // Disable changing student when editing
                      ),
                const SizedBox(height: 16),
                _buildTextField('Monto', _amountController, const TextInputType.numberWithOptions(decimal: true), textColor, textMuted, borderColor),
                const SizedBox(height: 16),
                _buildTextField('Concepto (Ej. Colegiatura, Efectivo)', _conceptController, TextInputType.text, textColor, textMuted, borderColor),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(
                    labelText: 'Estado',
                    labelStyle: GoogleFonts.inter(color: textMuted),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
                  ),
                  style: GoogleFonts.inter(color: textColor),
                  items: [
                    DropdownMenuItem(value: 'pendiente', child: Text('Pendiente', style: TextStyle(color: textColor))),
                    DropdownMenuItem(value: 'validado', child: Text('Validado', style: TextStyle(color: textColor))),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _status = val);
                  },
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
                        : Text(widget.payment == null ? 'Registrar' : 'Guardar Cambios', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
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

  Widget _buildTextField(String label, TextEditingController controller, TextInputType type, Color textColor, Color textMuted, Color borderColor) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: GoogleFonts.inter(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: textMuted),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
      ),
    );
  }
}
