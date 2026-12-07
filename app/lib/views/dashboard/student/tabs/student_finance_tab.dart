import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:timeline_tile/timeline_tile.dart';

import '../../../../providers/student_provider.dart';
import '../../../../widgets/glass_card.dart';

class StudentFinanceTab extends StatelessWidget {
  const StudentFinanceTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textMuted = isDark ? Colors.white70 : Colors.black54;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: provider.fetchPayments,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Estado de Cuenta',
              style: GoogleFonts.inter(
                color: textColor,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ).animate().fadeIn().slideY(begin: -0.2),

          Expanded(
            child: provider.isLoadingFinance
                ? const Center(child: CircularProgressIndicator())
                : (provider.errorMessage != null && provider.payments.isEmpty)
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 120),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                children: [
                                  Text(
                                    provider.errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(color: textMuted),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: provider.fetchPayments,
                                    child: const Text('Reintentar'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                : provider.payments.isEmpty
                    ? Center(
                        child: Text(
                          'No hay pagos registrados',
                          style: GoogleFonts.inter(color: textMuted),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: provider.payments.length,
                        itemBuilder: (context, index) {
                          final payment = provider.payments[index];
                          final isFirst = index == 0;
                          final isLast = index == provider.payments.length - 1;

                          Color statusColor;
                          if (payment.status == 'validado') statusColor = const Color(0xFF4CAF50);
                          else if (payment.status == 'pendiente') statusColor = const Color(0xFFFFC107);
                          else statusColor = const Color(0xFFF44336);

                          return TimelineTile(
                            isFirst: isFirst,
                            isLast: isLast,
                            indicatorStyle: IndicatorStyle(
                              width: 20,
                              color: statusColor,
                              padding: const EdgeInsets.all(6),
                            ),
                            beforeLineStyle: LineStyle(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.2)
                                  : Colors.black.withValues(alpha: 0.15),
                            ),
                            endChild: GlassCard(
                              margin: const EdgeInsets.only(left: 16, bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '\$${payment.amount.toStringAsFixed(2)}',
                                        style: GoogleFonts.inter(
                                          color: textColor,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: statusColor.withValues(alpha: 0.5)),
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
                                  const SizedBox(height: 8),
                                  Text(
                                    payment.concept,
                                    style: GoogleFonts.inter(color: textMuted, fontSize: 14),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    payment.date,
                                    style: GoogleFonts.inter(color: textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.1),
                          );
                        },
                      ),
          ),
          const SizedBox(height: 100), // Space for bottom nav
        ],
      ),
      ),
    );
  }
}
