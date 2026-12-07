import 'package:flutter/material.dart';

class AdminSpecialtiesTab extends StatelessWidget {
  const AdminSpecialtiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold temporal para esta sección aislada
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Modal para Crear Nueva Especialidad
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // TODO: Recargar lista de especialidades de Backend
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: 5, // Mock data
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12.0),
              child: ExpansionTile(
                title: Text('Especialidad de Maquillaje ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('2 Semestres • 15 Materias'),
                children: [
                  ListTile(
                    title: const Text('Materias Registradas'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      // Ir a la vista de materias
                    },
                  ),
                  ListTile(
                    title: const Text('Asignar Docente'),
                    trailing: const Icon(Icons.person_add, size: 18),
                    onTap: () {
                      // Asignación
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
