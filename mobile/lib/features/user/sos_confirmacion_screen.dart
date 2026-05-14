import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/solicitud.dart';
import 'tracking_screen.dart';

/// Pantalla de confirmación que aparece inmediatamente después de
/// enviar el SOS. Muestra el estado "Solicitud recibida" y navega
/// al tracking después de 2 segundos o al tocar el botón.
class SosConfirmacionScreen extends StatefulWidget {
  final Solicitud solicitud;
  const SosConfirmacionScreen({super.key, required this.solicitud});

  @override
  State<SosConfirmacionScreen> createState() => _SosConfirmacionScreenState();
}

class _SosConfirmacionScreenState extends State<SosConfirmacionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scaleAnim;
  late Animation<double>   _fadeAnim;
  Timer? _autoNav;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();

    _scaleAnim = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _fadeAnim  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

    // Auto-navega al tracking en 3 segundos
    _autoNav = Timer(const Duration(seconds: 3), _irATracking);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _autoNav?.cancel();
    super.dispose();
  }

  void _irATracking() {
    _autoNav?.cancel();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const TrackingScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final tipo = widget.solicitud.tipoEmergencia?['nombre']
        as String? ?? 'Emergencia';

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Icono de check animado
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Container(
                    width: 120, height: 120,
                    margin: const EdgeInsets.only(bottom: 32),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success.withValues(alpha: 0.15),
                      border: Border.all(
                        color: AppColors.success, width: 3)),
                    child: const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 70),
                  ),
                ),

                // Título
                const Text('¡Solicitud Recibida!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white)),
                const SizedBox(height: 12),

                // Tipo de emergencia
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.emergency,
                        color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(tipo,
                        style: const TextStyle(
                          fontFamily: 'Poppins', color: Colors.white,
                          fontWeight: FontWeight.w600, fontSize: 15)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Estado
                const Text(
                  'Tu solicitud fue enviada al sistema.\nEstamos buscando el paramédico más cercano.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins', color: Colors.white70,
                    fontSize: 14, height: 1.5)),
                const SizedBox(height: 8),

                // Indicator de búsqueda
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 16, height: 16,
                      child: CircularProgressIndicator(
                        color: AppColors.warning,
                        strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text('Buscando paramédico disponible…',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 48),

                // Botón Ver estado
                ElevatedButton.icon(
                  onPressed: _irATracking,
                  icon : const Icon(Icons.map_outlined, size: 20),
                  label: const Text('Ver estado en el mapa',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
                ),
                const SizedBox(height: 12),

                // Texto auto-nav
                const Text('Redirigiendo automáticamente en 3 segundos…',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins', color: Colors.white38,
                    fontSize: 11)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
