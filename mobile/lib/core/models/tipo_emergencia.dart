import 'package:flutter/material.dart';

class TipoEmergencia {
  final int     id;
  final String  nombre;
  final String? descripcion;
  final int     prioridad;
  final String? iconoUrl;

  const TipoEmergencia({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.prioridad,
    this.iconoUrl,
  });

  factory TipoEmergencia.fromJson(Map<String, dynamic> json) => TipoEmergencia(
    id         : json['id']          as int,
    nombre     : json['nombre']      as String,
    descripcion: json['descripcion'] as String?,
    prioridad  : json['prioridad']   as int,
    iconoUrl   : json['icono_url']   as String?,
  );

  // ── Ícono basado en el nombre ────────────────────────────────────────────
  IconData get iconData {
    final n = nombre.toLowerCase();
    if (n.contains('accidente') || n.contains('trauma') || n.contains('choque')) {
      return Icons.car_crash;
    }
    if (n.contains('incendio') || n.contains('quema') || n.contains('fuego')) {
      return Icons.local_fire_department;
    }
    if (n.contains('cardíaco') || n.contains('cardiaco') ||
        n.contains('paro') || n.contains('corazón')) {
      return Icons.favorite;
    }
    if (n.contains('ahog') || n.contains('asfixia') || n.contains('respira')) {
      return Icons.air;
    }
    if (n.contains('hemo') || n.contains('sangre') || n.contains('herida')) {
      return Icons.water_drop;
    }
    if (n.contains('convuls') || n.contains('epilep')) {
      return Icons.bolt;
    }
    if (n.contains('quemadura') || n.contains('quema')) {
      return Icons.local_fire_department;
    }
    if (n.contains('fractura') || n.contains('hueso')) {
      return Icons.accessibility_new;
    }
    if (n.contains('intoxic') || n.contains('envenen')) {
      return Icons.warning_amber;
    }
    return Icons.medical_services;
  }

  // ── Color por prioridad ──────────────────────────────────────────────────
  Color get color {
    switch (prioridad) {
      case 1: return const Color(0xFFD32F2F);
      case 2: return const Color(0xFFF57C00);
      case 3: return const Color(0xFFFBC02D);
      default: return const Color(0xFF757575);
    }
  }

  String get emoji {
    switch (prioridad) {
      case 1: return '🔴';
      case 2: return '🟠';
      case 3: return '🟡';
      default: return '⚪';
    }
  }

  // ── Tipos hardcoded de fallback (si el backend está vacío) ───────────────
  static List<TipoEmergencia> get fallback => const [
    TipoEmergencia(
      id: 1, nombre: 'Accidente de tránsito',
      descripcion: 'Colisión vehicular o atropello',
      prioridad: 1),
    TipoEmergencia(
      id: 2, nombre: 'Urgencia médica',
      descripcion: 'Dolor en el pecho, dificultad respiratoria, etc.',
      prioridad: 1),
    TipoEmergencia(
      id: 3, nombre: 'Paro Cardíaco (RCP)',
      descripcion: 'Paciente sin pulso ni respiración',
      prioridad: 1),
    TipoEmergencia(
      id: 4, nombre: 'Incendio con heridos',
      descripcion: 'Quemaduras o inhalación de humo',
      prioridad: 2),
    TipoEmergencia(
      id: 5, nombre: 'Hemorragia grave',
      descripcion: 'Sangrado que no cede con presión',
      prioridad: 2),
    TipoEmergencia(
      id: 6, nombre: 'Convulsiones',
      descripcion: 'Crisis epiléptica o convulsiva',
      prioridad: 2),
    TipoEmergencia(
      id: 7, nombre: 'Ahogamiento / Asfixia',
      descripcion: 'Obstrucción de vías respiratorias',
      prioridad: 1),
    TipoEmergencia(
      id: 8, nombre: 'Otro',
      descripcion: 'Cualquier otra emergencia médica',
      prioridad: 3),
  ];
}
