class HistorialMedico {
  final int     id;
  final String  tipo;
  final String  descripcion;
  final String? medicamento;
  final String? dosis;

  const HistorialMedico({
    required this.id,
    required this.tipo,
    required this.descripcion,
    this.medicamento,
    this.dosis,
  });

  factory HistorialMedico.fromJson(Map<String, dynamic> json) =>
      HistorialMedico(
        id          : json['id'] as int,
        tipo        : json['tipo_historial'] as String? ?? '',
        descripcion : json['descripcion_historial'] as String? ?? '',
        medicamento : json['medicamento'] as String?,
        dosis       : json['dosis'] as String?,
      );

  Map<String, dynamic> toJson(int usuarioId) => {
    'usuario_id'            : usuarioId,
    'tipo_historial'        : tipo,
    'descripcion_historial' : descripcion,
    if (medicamento != null) 'medicamento': medicamento,
    if (dosis != null)       'dosis'      : dosis,
  };

  static const tipos = ['alergia', 'condicion', 'medicamento', 'cirugia', 'otro'];
}
