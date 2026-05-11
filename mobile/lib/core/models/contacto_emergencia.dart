class ContactoEmergencia {
  final int    id;
  final String nombre;
  final String telefono;
  final String relacion;

  const ContactoEmergencia({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.relacion,
  });

  // El backend devuelve: id, nombre, telefono, relacion
  factory ContactoEmergencia.fromJson(Map<String, dynamic> json) =>
      ContactoEmergencia(
        id      : json['id'] as int,
        nombre  : json['nombre']   as String? ?? '',
        telefono: json['telefono'] as String? ?? '',
        relacion: json['relacion'] as String? ?? '',
      );
}
