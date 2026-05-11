// Cada registro del backend es un paso individual de una guía de atención
class GuiaAp {
  final int    id;
  final int    paso;
  final String instruccion;
  final String? imagenUrl;
  final String? videoUrl;

  const GuiaAp({
    required this.id,
    required this.paso,
    required this.instruccion,
    this.imagenUrl,
    this.videoUrl,
  });

  factory GuiaAp.fromJson(Map<String, dynamic> json) => GuiaAp(
    id         : json['id'] as int,
    paso       : json['paso'] as int? ?? 0,
    instruccion: json['instruccion'] as String? ?? '',
    imagenUrl  : json['imagen_url'] as String?,
    videoUrl   : json['video_url'] as String?,
  );
}
