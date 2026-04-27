import 'package:flutter/material.dart';

class AppColors {
  static const primary     = Color(0xFFD32F2F); // rojo emergencia
  static const primaryDark = Color(0xFF9A0007);
  static const primaryLight= Color(0xFFFF6659);

  static const secondary   = Color(0xFF1565C0); // azul confianza
  static const background  = Color(0xFFF5F5F5);
  static const surface     = Color(0xFFFFFFFF);

  static const success     = Color(0xFF2E7D32);
  static const warning     = Color(0xFFF57C00);
  static const error       = Color(0xFFC62828);

  static const textPrimary   = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const textHint      = Color(0xFFBDBDBD);

  static const divider = Color(0xFFE0E0E0);

  // Gradiente del botón SOS
  static const sosGradient = LinearGradient(
    colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Estados de solicitud
  static const estadoColors = {
    'pendiente' : Color(0xFFFFA000),
    'asignada'  : Color(0xFF1976D2),
    'en_camino' : Color(0xFF7B1FA2),
    'en_escena' : Color(0xFF388E3C),
    'finalizada': Color(0xFF2E7D32),
    'cancelada' : Color(0xFF757575),
  };
}
