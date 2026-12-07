import 'package:flutter/material.dart';

class AdminPaymentsTab extends StatelessWidget {
  const AdminPaymentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // TODO: Fecth de pagos pendientes y validados
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: 8,
        itemBuilder: (context, index) {
          final isPending = index % 2 == 0;
          return Card(
            margin: const EdgeInsets.only(bottom: 12.0),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.grey,
                child: Icon(Icons.receipt, color: Colors.white),
              ),
              title: Text('Mensualidad Alumno ${index + 1}'),
              subtitle: Text(isPending ? 'Pendiente de Validación' : 'Aprobado'),
              trailing: isPending 
                  ? TextButton(
                      onPressed: () {
                        // Flujo de validación (aprobar/rechazar screenshot)
                      },
                      child: const Text('Revisar'),
                    )
                  : const Icon(Icons.check_circle, color: Colors.green),
            ),
          );
        },
      ),
    );
  }
}
