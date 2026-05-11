import '../constants/api_constants.dart';
import '../models/solicitud.dart';
import '../services/api_service.dart';

class ParamedicoService {
  static Future<List<Solicitud>> getSolicitudesPendientes() async {
    final res  = await ApiService.get(ApiConstants.solicitudesPendientes);
    final data = res.data['data'] ?? res.data;
    return (data as List)
        .map((e) => Solicitud.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<Solicitud> getSolicitud(int id) async {
    final res = await ApiService.get('${ApiConstants.solicitudes}/$id');
    return Solicitud.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<void> actualizarEstado(int solicitudId, String nuevoEstado) async {
    await ApiService.post(
      '${ApiConstants.baseUrl}/historial-estados',
      data: {
        'solicitud_ambulancia_id': solicitudId,
        'estado_historial'       : nuevoEstado,
      },
    );
  }

  static Future<void> enviarUbicacion({
    required int    ambulanciaId,
    required double lat,
    required double lng,
  }) async {
    await ApiService.post(ApiConstants.ubicaciones, data: {
      'ambulancia_id'      : ambulanciaId,
      'lat_ubicacion'      : lat,
      'lng_ubicacion'      : lng,
    });
  }
}
