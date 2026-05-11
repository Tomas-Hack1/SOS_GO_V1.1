import '../constants/api_constants.dart';
import '../models/historial_medico.dart';
import '../services/api_service.dart';

class HistorialMedicoService {
  static Future<List<HistorialMedico>> getPorUsuario(int usuarioId) async {
    final res  = await ApiService.get(ApiConstants.historialMedicoPorUsuario(usuarioId));
    final data = res.data['data'] ?? res.data;
    return (data as List)
        .map((e) => HistorialMedico.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<HistorialMedico> crear({
    required int    usuarioId,
    required String tipo,
    required String descripcion,
    String?         medicamento,
    String?         dosis,
  }) async {
    final res = await ApiService.post(ApiConstants.historialMedico, data: {
      'usuario_id'            : usuarioId,
      'tipo_historial'        : tipo,
      'descripcion_historial' : descripcion,
      if (medicamento != null) 'medicamento': medicamento,
      if (dosis != null)       'dosis'      : dosis,
    });
    final data = res.data['data'] ?? res.data;
    return HistorialMedico.fromJson(data as Map<String, dynamic>);
  }

  static Future<void> eliminar(int id) async {
    await ApiService.delete('${ApiConstants.historialMedico}/$id');
  }
}
