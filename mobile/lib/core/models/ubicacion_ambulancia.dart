class UbicacionAmbulancia {
  final int id;
  final int ambulanciaId;
  final double lat;
  final double lng;
  final int velocidadKmh;
  final DateTime registradoEn;

  UbicacionAmbulancia({
    required this.id,
    required this.ambulanciaId,
    required this.lat,
    required this.lng,
    required this.velocidadKmh,
    required this.registradoEn,
  });

  factory UbicacionAmbulancia.fromJson(Map<String, dynamic> json) => UbicacionAmbulancia(
    id: json['id'] as int,
    ambulanciaId: json['ambulancia_id'] as int,
    lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
    lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
    velocidadKmh: json['velocidad_kmh'] as int? ?? 0,
    registradoEn: DateTime.parse(json['registrado_en'].toString()),
  );
}