class HistorialMedico {
  final int     id;
  final String  tipo;
  final String  descripcion;
  final String? fechaInicio;
  final bool    activo;

  const HistorialMedico({
    required this.id,
    required this.tipo,
    required this.descripcion,
    this.fechaInicio,
    this.activo = true,
  });

  factory HistorialMedico.fromJson(Map<String, dynamic> json) =>
      HistorialMedico(
        id         : json['id'] as int,
        tipo       : json['tipo'] as String? ?? '',
        descripcion: json['descripcion'] as String? ?? '',
        fechaInicio: json['fecha_inicio'] as String?,
        activo     : json['activo'] as bool? ?? true,
      );

  // Tipos válidos según el backend
  static const tipos = ['alergia', 'condicion', 'medicamento', 'cirugia'];

  String get tipoLabel {
    switch (tipo) {
      case 'alergia'    : return 'Alergia';
      case 'condicion'  : return 'Condición';
      case 'medicamento': return 'Medicamento';
      case 'cirugia'    : return 'Cirugía';
      default           : return tipo;
    }
  }

  String get emoji {
    switch (tipo) {
      case 'alergia'    : return '⚠️';
      case 'condicion'  : return '🫀';
      case 'medicamento': return '💊';
      case 'cirugia'    : return '🔬';
      default           : return '📋';
    }
  }
}
