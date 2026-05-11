class ContactoEmergencia {
  final int    id;
  final String nombre;
  final String telefono;
  final String relacion;
  final bool   esPrincipal;

  const ContactoEmergencia({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.relacion,
    required this.esPrincipal,
  });

  factory ContactoEmergencia.fromJson(Map<String, dynamic> json) =>
      ContactoEmergencia(
        id         : json['id'] as int,
        nombre     : json['nombre_contacto'] as String,
        telefono   : json['telefono_contacto'] as String,
        relacion   : json['relacion_contacto'] as String? ?? '',
        esPrincipal: json['es_principal'] as bool? ?? false,
      );

  Map<String, dynamic> toJson(int usuarioId) => {
    'usuario_id'          : usuarioId,
    'nombre_contacto'     : nombre,
    'telefono_contacto'   : telefono,
    'relacion_contacto'   : relacion,
    'es_principal'        : esPrincipal,
  };
}
