import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ax_app/main.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  testWidgets('Verificar que el Login cargue correctamente', (WidgetTester tester) async {
    // Inicializamos Hive de forma simulada para el test
    await Hive.initFlutter();
    await Hive.openBox('authBox');

    // Clase principal renombrada a PaulusApp
    await tester.pumpWidget(const PaulusApp());

    // Verificamos que aparezca el título de la escuela
    expect(find.text('PAULUS'), findsOneWidget);
    
    // Verificamos que existan los campos de texto
    expect(find.byType(TextField), findsNWidgets(2));
    
    // Verificamos que exista el botón de iniciar sesión
    expect(find.text('INICIAR SESIÓN'), findsOneWidget);
  });
}