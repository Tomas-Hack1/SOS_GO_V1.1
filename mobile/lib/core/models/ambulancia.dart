import 'estacion.dart';
import 'turno.dart';

class Ambulancia {
  final int id;
  final String placa;
  final String? nombre;
  final String estado;
  final bool gpsActivo;
  final Estacion? estacion;
  final List<Turno>? turnos;

  Ambulancia({
    required this.id,
    required this.placa,
    this.nombre,
    required this.estado,
    required this.gpsActivo,
    this.estacion,
    this.turnos,
  });

  factory Ambulancia.fromJson(Map<String, dynamic> json) => Ambulancia(
        id: json['id'] as int,
        placa: json['placa'] as String? ?? '',
        nombre: json['nombre'] as String?,
        estado: json['estado'] as String? ?? 'disponible',
        gpsActivo: json['gps_activo'] ==1 || json['gps_activo'] == true,
        estacion: json['estacion'] != null ? Estacion.fromJson(json['estacion']) : null,
        turnos: json['turnos'] != null
            ? (json['turnos'] as List).map((i) => Turno.fromJson(i)).toList()
            : null,
      );

}