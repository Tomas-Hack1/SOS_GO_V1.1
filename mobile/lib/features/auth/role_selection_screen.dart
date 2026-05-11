import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'login_screen.dart';
import 'login_paramedico_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // Logo y título
              FadeInDown(
                child: Column(
                  children: [
                    Container(
                      width: 100, height: 100,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.emergency, color: Colors.white, size: 56),
                    ),
                    const SizedBox(height: 24),
                    const Text('SOS Go',
                      style: TextStyle(
                        fontFamily : 'Poppins',
                        fontSize   : 36,
                        fontWeight : FontWeight.w900,
                        color      : AppColors.primary,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Emergencias médicas al instante',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize  : 14,
                        color     : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Selección de rol
              FadeInUp(delay: const Duration(milliseconds: 200), child:
                const Text('¿Cómo deseas ingresar?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily : 'Poppins',
                    fontSize   : 18,
                    fontWeight : FontWeight.w600,
                    color      : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botón Usuario
              FadeInLeft(delay: const Duration(milliseconds: 300), child:
                _RoleCard(
                  icon       : Icons.person,
                  title      : 'Soy Usuario',
                  subtitle   : 'Solicita una ambulancia en emergencias',
                  color      : AppColors.primary,
                  onTap      : () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen())),
                ),
              ),
              const SizedBox(height: 16),

              // Botón Paramédico
              FadeInRight(delay: const Duration(milliseconds: 400), child:
                _RoleCard(
                  icon       : Icons.local_hospital,
                  title      : 'Soy Paramédico',
                  subtitle   : 'Accede al panel de atención de emergencias',
                  color      : AppColors.secondary,
                  onTap      : () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LoginParamedicoScreen())),
                ),
              ),

              const Spacer(),

              FadeInUp(delay: const Duration(milliseconds: 500), child:
                const Text('SOS Go v1.0 — Todos los derechos reservados',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize  : 11,
                    color     : AppColors.textHint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String   title;
  final String   subtitle;
  final Color    color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color       : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap       : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding    : const EdgeInsets.all(20),
          decoration : BoxDecoration(
            color       : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border      : Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
            boxShadow   : const [BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(
            children: [
              Container(
                width : 52, height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                      style: TextStyle(
                        fontFamily : 'Poppins',
                        fontWeight : FontWeight.w700,
                        fontSize   : 16,
                        color      : color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize  : 12,
                        color     : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: color, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
