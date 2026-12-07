import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/glass_button.dart';
import '../../widgets/glass_text_field.dart';
import 'role_dispatcher_screen.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
    ));
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Por favor, ingresa tus credenciales.'),
          backgroundColor: Colors.redAccent.withOpacity(0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(email, password);

    if (mounted) {
      if (success) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const RoleDispatcherScreen(),
            transitionsBuilder: (_, anim, __, child) {
              return FadeTransition(opacity: anim, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Error de autenticación'),
            backgroundColor: Colors.redAccent.withOpacity(0.9),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? Colors.white : AppColors.deepPurple;
    final subtitleColor = isDark ? Colors.white60 : Colors.black54;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo con gradiente premium
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        const Color(0xFF0A0118),
                        const Color(0xFF1A0538),
                        const Color(0xFF2D1060),
                        const Color(0xFF1A0538),
                        const Color(0xFF0A0118),
                      ]
                    : [
                        const Color(0xFFF8F4FF),
                        const Color(0xFFEDE4F8),
                        AppColors.roseGold.withOpacity(0.3),
                        const Color(0xFFF8F4FF),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: isDark
                    ? [0.0, 0.25, 0.5, 0.75, 1.0]
                    : [0.0, 0.3, 0.7, 1.0],
              ),
            ),
          ),

          // Círculos decorativos de fondo
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? [
                          AppColors.deepPurple.withOpacity(0.3),
                          Colors.transparent,
                        ]
                      : [
                          AppColors.deepPurple.withOpacity(0.1),
                          Colors.transparent,
                        ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? [
                          AppColors.roseGold.withOpacity(0.2),
                          Colors.transparent,
                        ]
                      : [
                          AppColors.roseGold.withOpacity(0.15),
                          Colors.transparent,
                        ],
                ),
              ),
            ),
          ),

          // Contenido principal
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo animado
                      ScaleTransition(
                        scale: _scaleAnim,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [
                                      AppColors.deepPurple.withOpacity(0.3),
                                      AppColors.roseGold.withOpacity(0.2),
                                    ]
                                  : [
                                      AppColors.deepPurple.withOpacity(0.1),
                                      AppColors.roseGold.withOpacity(0.1),
                                    ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withOpacity(0.15)
                                  : AppColors.deepPurple.withOpacity(0.2),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.deepPurple.withOpacity(isDark ? 0.3 : 0.15),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            CupertinoIcons.scissors_alt,
                            size: 64,
                            color: accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Nombre de la app
                      Text(
                        'PAULUS',
                        style: GoogleFonts.montserrat(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                          letterSpacing: 6.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Escuela de Belleza',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: subtitleColor,
                          letterSpacing: 3.0,
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Campo de correo
                      GlassTextField(
                        controller: _emailController,
                        hintText: 'Correo Electrónico',
                        prefixIcon: CupertinoIcons.mail,
                      ),
                      const SizedBox(height: 16),

                      // Campo de contraseña
                      GlassTextField(
                        controller: _passwordController,
                        hintText: 'Contraseña',
                        prefixIcon: CupertinoIcons.lock,
                        isPassword: true,
                      ),
                      const SizedBox(height: 36),

                      // Botón de login
                      GlassButton(
                        text: 'INICIAR SESIÓN',
                        onPressed: _handleLogin,
                        isLoading: isLoading,
                      ),
                      const SizedBox(height: 32),

                      // Footer decorativo
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 30,
                            height: 1,
                            color: subtitleColor.withOpacity(0.3),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(
                              CupertinoIcons.sparkles,
                              size: 16,
                              color: subtitleColor.withOpacity(0.5),
                            ),
                          ),
                          Container(
                            width: 30,
                            height: 1,
                            color: subtitleColor.withOpacity(0.3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Sistema de Gestión Académica',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: subtitleColor.withOpacity(0.6),
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
