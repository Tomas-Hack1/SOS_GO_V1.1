import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class SosLogo extends StatelessWidget {
  final double size;
  final bool   animated;

  const SosLogo({super.key, this.size = 100, this.animated = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width : size,
      height: size,
      child : CustomPaint(
        painter: _SosLogoPainter(),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_hospital_rounded,
                color: Colors.white, size: size * 0.36),
              Text('SOS',
                style: TextStyle(
                  fontFamily  : 'Poppins',
                  color       : Colors.white,
                  fontSize    : size * 0.18,
                  fontWeight  : FontWeight.w900,
                  letterSpacing: size * 0.03,
                  height      : 0.9,
                )),
            ],
          ),
        ),
      ),
    );
  }
}

class _SosLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Sombra exterior
    final shadowPaint = Paint()
      ..color       = AppColors.primary.withValues(alpha: 0.3)
      ..maskFilter  = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, radius * 0.95, shadowPaint);

    // Gradiente principal
    final gradPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFEF5350), Color(0xFFB71C1C)],
        center: Alignment(-0.3, -0.3),
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius * 0.92, gradPaint);

    // Anillo blanco exterior
    final ringPaint = Paint()
      ..color       = Colors.white.withValues(alpha: 0.25)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03;
    canvas.drawCircle(center, radius * 0.84, ringPaint);

    // Arcos de la cruz de emergencia en el borde
    final arcPaint = Paint()
      ..color       = Colors.white.withValues(alpha: 0.15)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025
      ..strokeCap   = StrokeCap.round;

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * math.pi / 180;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.76),
        angle,
        0.6,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Logo animado para el splash
class SosLogoAnimado extends StatefulWidget {
  final double size;
  const SosLogoAnimado({super.key, this.size = 100});

  @override
  State<SosLogoAnimado> createState() => _SosLogoAnimadoState();
}

class _SosLogoAnimadoState extends State<SosLogoAnimado>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;
  late Animation<double>   _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl    = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _scale   = Tween<double>(begin: 1.0, end: 1.08)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _opacity = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ctrl,
    builder: (_, __) => Opacity(
      opacity: _opacity.value,
      child  : Transform.scale(
        scale: _scale.value,
        child: SosLogo(size: widget.size),
      ),
    ),
  );
}
