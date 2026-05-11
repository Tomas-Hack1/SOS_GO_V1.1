import 'ambulancia.dart';
import 'paramedico.dart';

class Turno {
  final int id;
  final DateTime horaInicio;
  final DateTime? horaFin;
  final String estado;
  final Paramedico? paramedico;
  final Ambulancia? ambulancia;

  Turno({
    required this.id,
    required this.horaInicio,
    this.horaFin,
    required this.estado,
    this.paramedico,
    this.ambulancia,
  });

  factory Turno.fromJson(Map<String, dynamic> json) => Turno(
    id: json['id'] as int,
    horaInicio: DateTime.parse(json['hora_inicio'].toString()),
    horaFin: json['hora_fin'] != null ? DateTime.parse(json['hora_fin'].toString()) : null,
    estado: json['estado'] as String? ?? 'activo',
    paramedico: json['paramedico'] != null ? Paramedico.fromJson(json['paramedico']) : null,
    ambulancia: json['ambulancia'] != null ? Ambulancia.fromJson(json['ambulancia']) : null,
  );
}