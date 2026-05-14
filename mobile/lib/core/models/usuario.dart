class Usuario {
  final int    id;
  final String nombre;
  final String apellidos;
  final String nombreCompleto;
  final String username;
  final String email;
  final String tipoDoc;
  final String numDoc;
  final String telefono;
  final String tipoSangre;
  final String? fotoUrl;
  final String rol;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.apellidos,
    required this.nombreCompleto,
    required this.username,
    required this.email,
    required this.tipoDoc,
    required this.numDoc,
    required this.telefono,
    required this.tipoSangre,
    this.fotoUrl,
    required this.rol,
  });

  /// Construye un Usuario desde la respuesta de AuthParamedicoController
  factory Usuario.fromParamedicoJson(Map<String, dynamic> json) => Usuario(
    id            : json['id'] as int,
    nombre        : json['nombre'] as String,
    apellidos     : json['apellidos'] as String,
    nombreCompleto: '${json['nombre']} ${json['apellidos']}',
    username      : json['username'] as String,
    email         : '${json['username']}@paramedico.sosgo',
    tipoDoc       : 'LIC',
    numDoc        : json['num_licencia'] as String? ?? '',
    telefono      : json['telefono']    as String? ?? '',
    tipoSangre    : json['especialidad'] as String? ?? '',
    fotoUrl       : json['foto_url']    as String?,
    rol           : 'paramedico',
  );

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
    id             : json['id'] as int,
    nombre         : json['nombre'] as String,
    apellidos      : json['apellidos'] as String,
    nombreCompleto : json['nombre_completo'] as String,
    username       : json['username'] as String,
    email          : json['email'] as String,
    tipoDoc        : json['tipo_doc'] as String,
    numDoc         : json['num_doc'] as String,
    telefono       : json['telefono'] as String,
    tipoSangre     : json['tipo_sangre'] as String,
    fotoUrl        : json['foto_url'] as String?,
    rol            : json['rol'] as String,
  );
}
