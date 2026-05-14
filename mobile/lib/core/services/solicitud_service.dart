import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';
import '../constants/api_constants.dart';
import '../models/solicitud.dart';
import '../models/tipo_emergencia.dart';
import '../services/api_service.dart';

class SolicitudService {
  static Future<List<TipoEmergencia>> getTiposEmergencia() async {
    try {
      final res  = await ApiService.get(ApiConstants.tiposEmergencia);
      final data = res.data['data'] ?? res.data;
      final lista = (data as List)
          .map((e) => TipoEmergencia.fromJson(e as Map<String, dynamic>))
          .toList();
      // Si el backend devuelve lista vacía, usar los tipos hardcoded
      return lista.isEmpty ? TipoEmergencia.fallback : lista;
    } catch (_) {
      return TipoEmergencia.fallback;
    }
  }

  static Future<Solicitud> crearSolicitud({
    required int    usuarioId,
    required int    tipoEmergenciaId,
    required double lat,
    required double lng,
    String?         notas,
    bool            esParaOtro = false,
  }) async {
    final res = await ApiService.post(ApiConstants.solicitudes, data: {
      'usuario_id'             : usuarioId,
      'tipo_emergencia_id'     : tipoEmergenciaId,
      'lat_solicitud'          : lat,
      'lng_solicitud'          : lng,
      'notas_solicitud'        : notas,
      'es_para_otro_solicitud' : esParaOtro,
    });
    return Solicitud.fromJson(_unwrap(res.data));
  }

  static Future<Solicitud> getSolicitud(int id) async {
    final res = await ApiService.get('${ApiConstants.solicitudes}/$id');
    return Solicitud.fromJson(_unwrap(res.data));
  }

  /// Extrae el objeto de la respuesta tanto si viene plano como envuelto en {data:…}
  static Map<String, dynamic> _unwrap(dynamic raw) {
    if (raw is Map<String, dynamic> && raw.containsKey('data') && raw['data'] is Map) {
      return raw['data'] as Map<String, dynamic>;
    }
    return raw as Map<String, dynamic>;
  }

  static Future<List<Solicitud>> getMisSolicitudes(int usuarioId) async {
    final url  = '${ApiConstants.baseUrl}/usuarios/$usuarioId/solicitudes';
    final res  = await ApiService.get(url);
    final data = res.data['data'] ?? res.data;
    return (data as List)
        .map((e) => Solicitud.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> cancelar(int solicitudId) async {
    await ApiService.patch(
      '${ApiConstants.solicitudes}/$solicitudId',
      data: {'estado_historial': 'cancelada'},
    );
  }

  /// Última ubicación GPS conocida de una ambulancia
  static Future<LatLng?> getUbicacionAmbulancia(int ambulanciaId) async {
    try {
      final res = await ApiService.get(
          '${ApiConstants.baseUrl}/ambulancias/$ambulanciaId/ubicacion');
      final lat = double.parse(res.data['lat'].toString());
      final lng = double.parse(res.data['lng'].toString());
      return LatLng(lat, lng);
    } on DioException {
      return null;
    }
  }

  /// Lista de ambulancias disponibles con su última ubicación
  /// Devuelve: [{'id': 1, 'placa': 'ABC', 'lat': x, 'lng': y}, ...]
  static Future<List<Map<String, dynamic>>> getAmbulanciaDisponibles() async {
    try {
      final res  = await ApiService.get(ApiConstants.ambulanciasDisponibles);
      final data = res.data is List
          ? res.data as List
          : (res.data['data'] as List? ?? []);

      final List<Map<String, dynamic>> result = [];

      for (final a in data) {
        final amb = a as Map<String, dynamic>;
        if (amb['gps_activo'] == true) {
          final loc = await getUbicacionAmbulancia(amb['id'] as int);
          result.add({
            'id'   : amb['id'],
            'placa': amb['placa'] ?? '',
            'tipo' : (amb['tipo'] as Map?)?.entries.firstOrNull?.value ?? 'SVB',
            'lat'  : loc?.latitude,
            'lng'  : loc?.longitude,
          });
        }
      }
      return result;
    } catch (_) {
      return [];
    }
  }
}
