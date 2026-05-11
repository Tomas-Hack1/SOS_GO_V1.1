class CoberturaSalud {
  final int     id;
  final String? eps;
  final String? arl;
  final String? regimen;
  final bool    soatVigente;
  final bool    donanteOrganos;
  final String? fechaInicio;
  final String? fechaFin;

  const CoberturaSalud({
    required this.id,
    this.eps,
    this.arl,
    this.regimen,
    this.soatVigente    = false,
    this.donanteOrganos = false,
    this.fechaInicio,
    this.fechaFin,
  });

  factory CoberturaSalud.fromJson(Map<String, dynamic> json) => CoberturaSalud(
    id             : json['id'] as int,
    eps            : json['eps'] as String?,
    arl            : json['arl'] as String?,
    regimen        : json['regimen'] as String?,
    soatVigente    : json['soat_vigente'] as bool? ?? false,
    donanteOrganos : json['donante_organos'] as bool? ?? false,
    fechaInicio    : json['fecha_inicio'] as String?,
    fechaFin       : json['fecha_fin'] as String?,
  );

  static const regimenes = ['contributivo', 'subsidiado', 'especial'];
}
