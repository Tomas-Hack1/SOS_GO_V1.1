import '../constants/api_constants.dart';
import '../models/cobertura_salud.dart';
import '../services/api_service.dart';

class CoberturaSaludService {
  static Future<CoberturaSalud?> getPorUsuario(int usuarioId) async {
    try {
      final res = await ApiService.get(ApiConstants.coberturaSaludPorUsuario(usuarioId));
      return CoberturaSalud.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<CoberturaSalud> guardar({
    required int     usuarioId,
    String?          eps,
    String?          arl,
    String?          regimen,
    bool             soatVigente    = false,
    bool             donanteOrganos = false,
  }) async {
    final res = await ApiService.post(ApiConstants.coberturaSalud, data: {
      'usuario_id'                : usuarioId,
      if (eps != null)    'eps_cobertura'             : eps,
      if (arl != null)    'arl_cobertura'             : arl,
      if (regimen != null)'regimen_cobertura'          : regimen,
      'soat_vigente_cobertura'    : soatVigente,
      'donante_organos_cobertura' : donanteOrganos,
    });
    final data = res.data['data'] ?? res.data;
    return CoberturaSalud.fromJson(data as Map<String, dynamic>);
  }
}
