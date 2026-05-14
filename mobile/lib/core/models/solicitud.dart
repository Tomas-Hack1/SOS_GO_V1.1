class Solicitud {
  final int       id;
  final double    lat;
  final double    lng;
  final String?   notas;
  final bool      esParaOtro;
  final int?      tiempoEstimado;
  final DateTime  fechaHora;
  final String    estadoActual;
  final Map<String, dynamic>? ambulancia;
  final Map<String, dynamic>? tipoEmergencia;
  final Map<String, dynamic>? usuario; // incluido cuando backend carga la relación

  const Solicitud({
    required this.id,
    required this.lat,
    required this.lng,
    this.notas,
    required this.esParaOtro,
    this.tiempoEstimado,
    required this.fechaHora,
    required this.estadoActual,
    this.ambulancia,
    this.tipoEmergencia,
    this.usuario,
  });

  factory Solicitud.fromJson(Map<String, dynamic> json) => Solicitud(
    id             : json['id']             as int,
    lat            : double.parse(json['lat'].toString()),
    lng            : double.parse(json['lng'].toString()),
    notas          : json['notas']          as String?,
    esParaOtro     : json['es_para_otro']   as bool? ?? false,
    tiempoEstimado : json['tiempo_estimado'] as int?,
    fechaHora      : DateTime.parse(json['fecha_hora'] as String),
    estadoActual   : json['estado_actual']  as String? ?? 'pendiente',
    ambulancia     : json['ambulancia']     as Map<String, dynamic>?,
    tipoEmergencia : json['tipo_emergencia'] as Map<String, dynamic>?,
    usuario        : json['usuario']        as Map<String, dynamic>?,
  );

  /// ID del usuario que creó la solicitud (para buscar su historial médico)
  int? get usuarioId => usuario?['id'] as int?;

  /// Nombre del paciente
  String get nombrePaciente {
    if (usuario == null) return 'Paciente';
    final n = usuario!['nombre']    as String? ?? '';
    final a = usuario!['apellidos'] as String? ?? '';
    return '$n $a'.trim().isEmpty ? 'Paciente' : '$n $a'.trim();
  }

  bool get estaActiva =>
      ['pendiente', 'asignada', 'en_camino', 'en_escena'].contains(estadoActual);
}
