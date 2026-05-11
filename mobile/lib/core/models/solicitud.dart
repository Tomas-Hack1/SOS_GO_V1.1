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
  });

  factory Solicitud.fromJson(Map<String, dynamic> json) => Solicitud(
    id             : json['id'] as int,
    lat            : (json['lat'] as num).toDouble(),
    lng            : (json['lng'] as num).toDouble(),
    notas          : json['notas'] as String?,
    esParaOtro     : json['es_para_otro'] as bool? ?? false,
    tiempoEstimado : json['tiempo_estimado'] as int?,
    fechaHora      : _parseFecha(json['fecha_hora']),
    estadoActual   : json['estado_actual'] as String? ?? 'pendiente',
    ambulancia     : json['ambulancia'] as Map<String, dynamic>?,
    tipoEmergencia : json['tipo_emergencia'] as Map<String, dynamic>?,
  );

  static DateTime _parseFecha(dynamic valor) {
    if (valor == null) return DateTime.now();
    try {
      return DateTime.parse(valor.toString());
    } catch (_) {
      return DateTime.now();
    }
  }

  bool get estaActiva => ['pendiente', 'asignada', 'en_camino', 'en_escena'].contains(estadoActual);
}
