import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/solicitud.dart';
import '../services/api_service.dart';

class ParamedicoService {
  static Future<List<Solicitud>> getSolicitudesPendientes() async {
    try {
      final res  = await ApiService.get(ApiConstants.solicitudesPendientes);
      final data = res.data['data'] ?? res.data;
      return (data as List)
          .map((e) => Solicitud.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  static Future<Solicitud> getSolicitud(int id) async {
    try {
      final res = await ApiService.get('${ApiConstants.solicitudes}/$id');
      return Solicitud.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  // Registra un nuevo estado en el historial de la solicitud
  // Backend espera: solicitud_id + estado_historial (POST /historial-estados)
  static Future<void> actualizarEstado(int solicitudId, String nuevoEstado) async {
    try {
      await ApiService.post(ApiConstants.historialEstados, data: {
        'solicitud_id'     : solicitudId,
        'estado_historial' : nuevoEstado,
      });
    } on DioException catch (e) {
      throw Exception(ApiService.mensajeError(e));
    }
  }

  static Future<void> enviarUbicacion({
    required int    ambulanciaId,
    required double lat,
    required double lng,
  }) async {
    try {
      await ApiService.post(ApiConstants.ubicaciones, data: {
        'ambulancia_id': ambulanciaId,
        'lat_ubicacion': lat,
        'lng_ubicacion': lng,
      });
    } on DioException catch (_) {
      // Silencioso — el GPS puede fallar sin interrumpir la app
    }
  }
}
