import '../constants/api_constants.dart';
import '../models/solicitud.dart';
import '../models/tipo_emergencia.dart';
import '../services/api_service.dart';

class SolicitudService {
  static Future<List<TipoEmergencia>> getTiposEmergencia() async {
    final res = await ApiService.get(ApiConstants.tiposEmergencia);
    final data = res.data['data'] ?? res.data;
    return (data as List)
        .map((e) => TipoEmergencia.fromJson(e as Map<String, dynamic>))
        .toList();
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

    return Solicitud.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<Solicitud> getSolicitud(int id) async {
    final res = await ApiService.get('${ApiConstants.solicitudes}/$id');
    return Solicitud.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<List<Solicitud>> getMisSolicitudes(int usuarioId) async {
    final url = '${ApiConstants.baseUrl}/usuarios/$usuarioId/solicitudes';
    final res = await ApiService.get(url);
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
}
