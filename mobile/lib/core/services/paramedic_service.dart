import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';
import '../constants/api_constants.dart';
import '../models/historial_medico.dart';
import '../models/solicitud.dart';
import 'api_service.dart';

class ParamedicService {
  // ── Turno ─────────────────────────────────────────────────────────────────

  /// Inicia turno → POST /api/turnos
  /// Requiere paramedico_id + ambulancia_id
  static Future<Map<String, dynamic>> iniciarTurno({
    required int paramedicoId,
    required int ambulanciaId,
  }) async {
    final res = await ApiService.post(ApiConstants.turnos, data: {
      'paramedico_id': paramedicoId,
      'ambulancia_id': ambulanciaId,
    });
    return res.data as Map<String, dynamic>;
  }

  /// Finaliza turno → PATCH /api/turnos/{id}/finalizar
  static Future<void> finalizarTurno(int turnoId) async {
    await ApiService.patch(ApiConstants.finalizarTurno(turnoId));
  }

  // ── Solicitudes (paramedico) ──────────────────────────────────────────────

  /// Solicitudes pendientes sin paramédico asignado
  static Future<List<Solicitud>> getSolicitudesPendientes() async {
    final res  = await ApiService.get(ApiConstants.solicitudesPendientes);
    final data = res.data['data'] ?? res.data;
    return (data as List)
        .map((e) => Solicitud.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Acepta solicitud → PATCH /api/solicitudes/{id}
  /// Asigna la ambulancia y pone estado 'asignada'
  static Future<Solicitud> aceptarSolicitud({
    required int solicitudId,
    required int ambulanciaId,
  }) async {
    final res = await ApiService.patch(
      '${ApiConstants.solicitudes}/$solicitudId',
      data: {
        'ambulancia_id'   : ambulanciaId,
        'estado_historial': 'asignada',
      },
    );
    return Solicitud.fromJson(res.data as Map<String, dynamic>);
  }

  /// Rechazar = simplemente no hacer nada en la API
  /// La solicitud sigue pendiente para otro paramédico
  static Future<void> rechazarSolicitud(int solicitudId) async {
    // No hay endpoint de rechazo; solo se remueve de la lista local
  }

  /// Actualiza el estado de una solicitud en servicio
  static Future<void> actualizarEstado({
    required int    solicitudId,
    required String estado,
  }) async {
    await ApiService.patch(
      '${ApiConstants.solicitudes}/$solicitudId',
      data: {'estado_historial': estado},
    );
  }

  /// Finaliza el servicio con estado del paciente
  static Future<void> finalizarServicio({
    required int    solicitudId,
    required String estadoPaciente,
    String?         notas,
  }) async {
    await ApiService.patch(
      '${ApiConstants.solicitudes}/$solicitudId',
      data: {
        'estado_historial': 'finalizada',
        'notas_solicitud' : notas,
      },
    );
  }

  // ── Historial médico ──────────────────────────────────────────────────────

  /// Historial del paciente: combina historial detalle + contactos + cobertura de salud
  static Future<HistorialMedico?> getHistorialPaciente(int usuarioId) async {
    try {
      // 1. Historial detalle (alergias, condiciones, medicamentos, cirugías)
      final hRes  = await ApiService.get(
          '${ApiConstants.baseUrl}/usuarios/$usuarioId/historial-medico');
      final hData = hRes.data is List
          ? hRes.data as List
          : (hRes.data['data'] as List? ?? []);

      List<String> porTipo(String tipo) => hData
          .where((e) => (e as Map)['tipo'] == tipo)
          .map((e) => e['descripcion'].toString())
          .toList();

      // 2. Contactos de emergencia
      List<ContactoEmergencia> contactos = [];
      try {
        final cRes  = await ApiService.get(
            '${ApiConstants.baseUrl}/usuarios/$usuarioId/contactos');
        final cData = cRes.data is List
            ? cRes.data as List
            : (cRes.data['data'] as List? ?? []);
        contactos = cData
            .map((e) => ContactoEmergencia.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}

      // 3. Cobertura de salud (EPS, ARL, régimen, SOAT)
      String? eps, arl, regimen;
      bool soatVigente = false, donanteOrganos = false;
      try {
        final cobRes = await ApiService.get(
            '${ApiConstants.baseUrl}/usuarios/$usuarioId/cobertura-salud');
        final cob = cobRes.data as Map<String, dynamic>;
        eps            = cob['eps']             as String?;
        arl            = cob['arl']             as String?;
        regimen        = cob['regimen']         as String?;
        soatVigente    = cob['soat_vigente']    as bool? ?? false;
        donanteOrganos = cob['donante_organos'] as bool? ?? false;
      } catch (_) {}

      return HistorialMedico(
        alergias           : porTipo('alergia'),
        condicionesMedicas : porTipo('condicion'),
        medicamentos       : porTipo('medicamento'),
        historialQuirurgico: porTipo('cirugia'),
        factoresRiesgo     : [],
        contactosEmergencia: contactos,
        eps                : eps,
        arl                : arl,
        regimen            : regimen,
        soatVigente        : soatVigente,
        donanteOrganos     : donanteOrganos,
      );
    } on DioException {
      return null;
    }
  }

  /// Historial médico del usuario autenticado
  static Future<HistorialMedico?> getMiHistorial() async {
    try {
      final res  = await ApiService.get(ApiConstants.historialMedico);
      final data = res.data['data'] ?? res.data;
      if (data is List && data.isNotEmpty) {
        return HistorialMedico.fromJson(data.first as Map<String, dynamic>);
      }
      if (data is Map) {
        return HistorialMedico.fromJson(data as Map<String, dynamic>);
      }
      return null;
    } on DioException {
      return null;
    }
  }

  /// Solo ambulancias en estado 'disponible' (endpoint público)
  static Future<List<Map<String, dynamic>>> getAmbulanciaDisponibles() async {
    try {
      final res  = await ApiService.get(ApiConstants.ambulanciasDisponibles);
      final data = res.data is List
          ? res.data as List
          : (res.data['data'] as List? ?? []);
      return data.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  /// Emite la posición GPS actual de la ambulancia al backend.
  /// Llamar cada ~5 s mientras el turno esté activo.
  /// Fallo silencioso: si hay error de red, se reintenta en el siguiente tick.
  static Future<void> emitirUbicacion({
    required int   ambulanciaId,
    required LatLng pos,
    int            velocidadKmh = 0,
  }) async {
    try {
      await ApiService.post(
        '${ApiConstants.baseUrl}/ubicaciones',
        data: {
          'ambulancia_id': ambulanciaId,
          'lat'          : pos.latitude,
          'lng'          : pos.longitude,
          'velocidad_kmh': velocidadKmh,
        },
      );
    } on DioException {
      // Fallo silencioso — el siguiente tick lo reintentará
    }
  }

  /// Devuelve el turno activo del paramédico o null si no tiene ninguno.
  static Future<Map<String, dynamic>?> getTurnoActivo(int paramedicoId) async {
    try {
      final res  = await ApiService.get(ApiConstants.turnosActivos);
      final data = res.data is List
          ? res.data as List
          : (res.data['data'] as List? ?? []);
      for (final item in data) {
        final turno = item as Map<String, dynamic>;
        final paramId = turno['paramedico']?['id'] as int?;
        if (paramId == paramedicoId) return turno;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// TODAS las ambulancias (requiere auth) — para mostrar estado al paramédico
  static Future<List<Map<String, dynamic>>> getAllAmbulancia() async {
    try {
      final res  = await ApiService.get('${ApiConstants.baseUrl}/ambulancias');
      final data = res.data is List
          ? res.data as List
          : (res.data['data'] as List? ?? []);
      return data.cast<Map<String, dynamic>>();
    } catch (_) {
      // Fallback: intentar con el endpoint público
      return getAmbulanciaDisponibles();
    }
  }
}
