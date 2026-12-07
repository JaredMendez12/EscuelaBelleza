import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/student_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/teacher_provider.dart';
import 'views/auth/role_dispatcher_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Inicializamos Hive
    await Hive.initFlutter();

    // Abrimos las cajas necesarias
    await Hive.openBox('authBox');
    await Hive.openBox('settingsBox');
  } catch (e) {
    // Permite iniciar app aunque falle storage local, evitando quedarse en splash.
    debugPrint('Hive init/open error: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkAuthStatus()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => TeacherProvider()),
      ],
      child: const PaulusApp(),
    ),
  );
}

class PaulusApp extends StatelessWidget {
  const PaulusApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Paulus - Escuela de Belleza',
      debugShowCheckedModeBanner: false,
      
      // CONFIGURACIÓN ESTÉTICA (RNF4 y Apple Guidelines)
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,

      // El enrutador dispatcher inicial
      home: const RoleDispatcherScreen(),
    );
  }
}