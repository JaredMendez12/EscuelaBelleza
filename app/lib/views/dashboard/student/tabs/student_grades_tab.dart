import 'package:flutter/material.dart';

class StudentGradesTab extends StatelessWidget {
  const StudentGradesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {},
      child: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.85,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.menu_book, size: 40, color: Colors.orange),
                  const SizedBox(height: 10),
                  Text('Materia ${index + 1}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  const Text('Docente: Ana López', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                  const Divider(),
                  const Text('Calif: 9.5', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
