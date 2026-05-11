class TipoAmbulancia {
  final int    id;
  final String nombre;
  final String sigla;
  final String descripcion;

  const TipoAmbulancia({
    required this.id,
    required this.nombre,
    required this.sigla,
    required this.descripcion,
  });

  factory TipoAmbulancia.fromJson(Map<String, dynamic> json) => TipoAmbulancia(
    id         : json['id'] as int,
    nombre     : json['nombre'] as String? ?? '',
    sigla      : json['sigla'] as String? ?? '',
    descripcion: json['descripcion'] as String? ?? '',
  );

  // Color según el tipo
  String get emoji {
    if (sigla.contains('UCI') || sigla.contains('ALS')) return '🚑';
    if (sigla.contains('BLS')) return '🏥';
    if (sigla.contains('TAB')) return '🚐';
    return '🚒';
  }
}
