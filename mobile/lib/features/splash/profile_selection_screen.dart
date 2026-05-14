import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import '../auth/paramedic_login_screen.dart';

class ProfileSelectionScreen extends StatelessWidget {
  const ProfileSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // ── Logo ──────────────────────────────────────────────────────
              FadeInDown(
                child: Column(
                  children: [
                    _LogoWidget(),
                    const SizedBox(height: 20),
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: 'SOS',
                            style: TextStyle(
                              fontFamily  : 'Poppins',
                              fontSize    : 42,
                              fontWeight  : FontWeight.w900,
                              color       : Colors.white,
                              letterSpacing: 2,
                            ),
                          ),
                          TextSpan(
                            text: 'GO',
                            style: TextStyle(
                              fontFamily  : 'Poppins',
                              fontSize    : 42,
                              fontWeight  : FontWeight.w900,
                              color       : Color(0xFF76C442),
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'TU BIENESTAR ES NUESTRA MISIÓN',
                      style: const TextStyle(
                        fontFamily   : 'Poppins',
                        fontSize     : 12,
                        color        : Colors.white54,
                        letterSpacing: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // ── Selector ──────────────────────────────────────────────────
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: Text(
                  'SELECCIONA TU PERFIL',
                  style: const TextStyle(
                    fontFamily   : 'Poppins',
                    fontSize     : 13,
                    color        : Colors.white60,
                    letterSpacing: 2,
                    fontWeight   : FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Botón Usuario ─────────────────────────────────────────────
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: _ProfileCard(
                  color: const Color(0xFFD32F2F),
                  icon : Icons.person,
                  title: 'Soy Usuario',
                  subtitle: 'Solicito una ambulancia',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Botón Paramédico ──────────────────────────────────────────
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: _ProfileCard(
                  color: Colors.white,
                  icon : Icons.local_shipping,
                  title: 'Soy Paramédico',
                  subtitle: 'Gestiono solicitudes',
                  titleColor: Colors.black87,
                  subtitleColor: Colors.black54,
                  iconColor: const Color(0xFFD32F2F),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ParamedicLoginScreen()),
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Logo widget ───────────────────────────────────────────────────────────────

class _LogoWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(
            color       : const Color(0xFF9575CD),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.medical_services, color: Colors.white, size: 44),
        ),
        Positioned(
          top: -6, left: 20,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color : Color(0xFFD32F2F),
              shape : BoxShape.circle,
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 14),
          ),
        ),
      ],
    );
  }
}

// ── Profile card ──────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final Color      color;
  final IconData   icon;
  final String     title;
  final String     subtitle;
  final Color      titleColor;
  final Color      subtitleColor;
  final Color      iconColor;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor   = Colors.white,
    this.subtitleColor= Colors.white70,
    this.iconColor    = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width : double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: BoxDecoration(
          color       : color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          Icon(icon, color: iconColor, size: 40),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
              style: TextStyle(
                fontFamily : 'Poppins',
                fontSize   : 18,
                fontWeight : FontWeight.w700,
                color      : titleColor,
              ),
            ),
            Text(subtitle,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize  : 13,
                color     : subtitleColor,
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
