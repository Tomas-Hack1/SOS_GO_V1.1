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
    id          : json['id'] as int,
    nombre      : json['nombre'] as String,
    descripcion : json['descripcion'] as String?,
    prioridad   : json['prioridad'] as int,
    iconoUrl    : json['icono_url'] as String?,
  );

  // Emoji segun prioridad para mostrar en la lista
  String get emoji {
    switch (prioridad) {
      case 1: return '🔴';
      case 2: return '🟠';
      case 3: return '🟡';
      default: return '⚪';
    }
  }
}
