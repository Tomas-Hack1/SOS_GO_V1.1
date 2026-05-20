import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/solicitud.dart';
import '../models/tipo_emergencia.dart';
import '../services/api_service.dart';

class SolicitudService {
  static Future<List<TipoEmergencia>> getTiposEmergencia() async {
    try {
      final res  = await ApiService.get(ApiConstants.tiposEmergencia);
      final data = res.data['data'] ?? res.data;
      return (data as List)
          .map((e) => TipoEmergencia.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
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
    try {
      final res = await ApiService.post(ApiConstants.solicitudes, data: {
        'usuario_id'             : usuarioId,
        'tipo_emergencia_id'     : tipoEmergenciaId,
        'lat_solicitud'          : lat,
        'lng_solicitud'          : lng,
        'notas_solicitud'        : notas,
        'es_para_otro_solicitud' : esParaOtro,
      });
      final data = res.data['data'] ?? res.data;
      return Solicitud.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  static Future<Solicitud> getSolicitud(int id) async {
    try {
      final res  = await ApiService.get('${ApiConstants.solicitudes}/$id');
      final data = res.data['data'] ?? res.data;
      return Solicitud.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  static Future<List<Solicitud>> getMisSolicitudes(int usuarioId) async {
    try {
      final res  = await ApiService.get(ApiConstants.solicitudesPorUsuario(usuarioId));
      final data = res.data['data'] ?? res.data;
      return (data as List)
          .map((e) => Solicitud.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  static Future<void> cancelar(int solicitudId) async {
    try {
      await ApiService.post(ApiConstants.historialEstados, data: {
        'solicitud_id'    : solicitudId,
        'estado_historial': 'cancelada',
      });
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }
}
