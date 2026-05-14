class ContactoEmergencia {
  final int?   id;
  final String nombre;
  final String relacion;
  final String telefono;

  const ContactoEmergencia({
    this.id,
    required this.nombre,
    required this.relacion,
    required this.telefono,
  });

  factory ContactoEmergencia.fromJson(Map<String, dynamic> json) =>
      ContactoEmergencia(
        id      : json['id']       as int?,
        nombre  : json['nombre']   as String? ?? '',
        relacion: json['relacion'] as String? ?? 'Familiar',
        telefono: json['telefono'] as String? ?? '',
      );
}

class HistorialMedico {
  final List<String>             alergias;
  final List<String>             condicionesMedicas;
  final List<String>             medicamentos;
  final List<String>             historialQuirurgico;
  final List<String>             factoresRiesgo;
  final List<ContactoEmergencia> contactosEmergencia;
  final String?                  regimen;
  final String?                  eps;
  final String?                  arl;
  final bool                     soatVigente;
  final bool                     donanteOrganos;
  final int?                     edad;

  const HistorialMedico({
    required this.alergias,
    required this.condicionesMedicas,
    required this.medicamentos,
    required this.historialQuirurgico,
    required this.factoresRiesgo,
    required this.contactosEmergencia,
    this.regimen,
    this.eps,
    this.arl,
    required this.soatVigente,
    required this.donanteOrganos,
    this.edad,
  });

  factory HistorialMedico.fromJson(Map<String, dynamic> json) {
    List<String> toList(dynamic v) {
      if (v == null) return [];
      if (v is List)  return v.map((e) => e.toString()).toList();
      if (v is String && v.isNotEmpty) return v.split(',').map((s) => s.trim()).toList();
      return [];
    }

    return HistorialMedico(
      alergias           : toList(json['alergias']),
      condicionesMedicas : toList(json['condiciones_medicas']),
      medicamentos       : toList(json['medicamentos']),
      historialQuirurgico: toList(json['historial_quirurgico']),
      factoresRiesgo     : toList(json['factores_riesgo']),
      contactosEmergencia: (json['contactos_emergencia'] as List? ?? [])
          .map((e) => ContactoEmergencia.fromJson(e as Map<String, dynamic>))
          .toList(),
      regimen      : json['regimen']        as String?,
      eps          : json['eps']            as String?,
      arl          : json['arl']            as String?,
      soatVigente  : json['soat_vigente']   as bool? ?? false,
      donanteOrganos: json['donante_organos'] as bool? ?? false,
      edad         : json['edad']           as int?,
    );
  }

  // Datos de muestra para cuando el backend no devuelve historial
  static HistorialMedico get empty => const HistorialMedico(
    alergias           : [],
    condicionesMedicas : [],
    medicamentos       : [],
    historialQuirurgico: [],
    factoresRiesgo     : [],
    contactosEmergencia: [],
    soatVigente        : false,
    donanteOrganos     : false,
  );
}
