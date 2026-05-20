class Paramedico {
  final int     id;
  final String  nombre;
  final String  apellidos;
  final String  username;
  final String  numLicencia;
  final String  telefono;
  final String? especialidad;
  final String? fotoUrl;
  final List<TurnoActivo> turnos;

  const Paramedico({
    required this.id,
    required this.nombre,
    required this.apellidos,
    required this.username,
    required this.numLicencia,
    required this.telefono,
    this.especialidad,
    this.fotoUrl,
    required this.turnos,
  });

  String get nombreCompleto => '$nombre $apellidos';

  TurnoActivo? get turnoActivo => turnos.isNotEmpty ? turnos.first : null;

  factory Paramedico.fromJson(Map<String, dynamic> json) => Paramedico(
    id          : json['id'] as int,
    nombre      : json['nombre'] as String,
    apellidos   : json['apellidos'] as String,
    username    : json['username'] as String,
    numLicencia : json['num_licencia'] as String,
    telefono    : json['telefono'] as String,
    especialidad: json['especialidad'] as String?,
    fotoUrl     : json['foto_url'] as String?,
    turnos      : (json['turnos'] as List<dynamic>? ?? [])
        .map((t) => TurnoActivo.fromJson(t as Map<String, dynamic>))
        .toList(),
  );
}

class TurnoActivo {
  final int    id;
  final String estado;
  final int?   ambulanciaId;
  final String? ambulanciaPlaca;
  final String? ambulanciaTipo;

  const TurnoActivo({
    required this.id,
    required this.estado,
    this.ambulanciaId,
    this.ambulanciaPlaca,
    this.ambulanciaTipo,
  });

  factory TurnoActivo.fromJson(Map<String, dynamic> json) {
    final ambulancia = json['ambulancia'] as Map<String, dynamic>?;
    final tipo       = ambulancia?['tipo'] as Map<String, dynamic>?;
    return TurnoActivo(
      id             : json['id'] as int,
      estado         : json['estado'] as String,
      ambulanciaId   : ambulancia?['id'] as int?,
      ambulanciaPlaca: ambulancia?['placa'] as String?,
      ambulanciaTipo : tipo?['nombre'] as String?,
    );
  }
}
