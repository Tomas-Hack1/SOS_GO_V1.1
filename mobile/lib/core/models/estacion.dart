import 'ambulancia.dart';
class Estacion {
  final int    id;
  final String nombre;
  final String direccion;
  final String ciudad;
  final double lat;
  final double lng;
  final List<Ambulancia>? ambulancias; 

  const Estacion({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.ciudad,
    required this.lat,
    required this.lng,
    this.ambulancias,
  });

  int get totalAmbulancias => ambulancias?.length ?? 0;


  factory Estacion.fromJson(Map<String, dynamic> json) => Estacion(
    id                 : json['id'] as int,
    nombre             : json['nombre'] as String? ?? '',
    direccion          : json['direccion'] as String? ?? '',
    ciudad             : json['ciudad'] as String? ?? '',
    lat                : (json['lat'] as num?)?.toDouble() ?? 0,
    lng                : (json['lng'] as num?)?.toDouble() ?? 0,
    ambulancias: json['ambulancias'] != null
        ? (json['ambulancias'] as List).map((i) => Ambulancia.fromJson(i)).toList()
        : null,
        
  );
}
