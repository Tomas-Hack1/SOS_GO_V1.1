import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/historial_medico.dart';
import '../models/solicitud.dart';
import '../services/location_service.dart';
import '../services/paramedic_service.dart';

enum ParamedicEstado { idle, enTurno, atendiendoEmergencia }

/// Radio de km dentro del cual se notifica al paramédico de una emergencia.
const _kmAlerta = 3.0;

// ── Historial de servicios completados ───────────────────────────────────────
class ServicioCompletado {
  final int     solicitudId;
  final String  tipoEmergencia;
  final String  nombrePaciente;
  final String  estadoPaciente;
  final String? notas;
  final DateTime fechaHora;

  ServicioCompletado({
    required this.solicitudId,
    required this.tipoEmergencia,
    required this.nombrePaciente,
    required this.estadoPaciente,
    this.notas,
    required this.fechaHora,
  });
}

// ── Notificación in-app para el paramédico ────────────────────────────────────
class NotificacionParamedico {
  final String   titulo;
  final String   cuerpo;
  final DateTime fechaHora;
  bool leida;

  NotificacionParamedico({
    required this.titulo,
    required this.cuerpo,
    required this.fechaHora,
    this.leida = false,
  });
}

class ParamedicProvider extends ChangeNotifier {
  ParamedicEstado  _estado              = ParamedicEstado.idle;
  List<Solicitud>  _pendientes          = [];
  Solicitud?       _solicitudActiva;
  HistorialMedico? _historialPaciente;
  LatLng?          _ubicacionActual;
  String?          _error;
  bool             _loading             = false;
  int?             _turnoId;
  int?             _ambulanciaId;
  String?          _ambulanciaPlaca;
  Timer?           _pollingTimer;
  Timer?           _emisionTimer;
  StreamSubscription<LatLng>? _gpsSub;
  final List<NotificacionParamedico> _notificaciones  = [];
  final List<ServicioCompletado>     _historialServicios = [];

  ParamedicEstado  get estado            => _estado;
  List<Solicitud>  get pendientes        => _pendientes;
  Solicitud?       get solicitudActiva   => _solicitudActiva;
  HistorialMedico? get historialPaciente => _historialPaciente;
  LatLng?          get ubicacionActual   => _ubicacionActual;
  String?          get error             => _error;
  bool             get loading           => _loading;
  int?             get ambulanciaId      => _ambulanciaId;
  String?          get ambulanciaPlaca   => _ambulanciaPlaca;
  List<NotificacionParamedico> get notificaciones =>
      List.unmodifiable(_notificaciones.reversed.toList());
  int get noLeidas => _notificaciones.where((n) => !n.leida).length;
  List<ServicioCompletado> get historialServicios =>
      List.unmodifiable(_historialServicios.reversed.toList());


  void marcarTodasLeidas() {
    for (final n in _notificaciones) { n.leida = true; }
    notifyListeners();
  }

  /// Solo las solicitudes a ≤ 3 km del paramédico
  List<Solicitud> get pendientesCercanos {
    if (_ubicacionActual == null) return _pendientes;
    const d = Distance();
    return _pendientes.where((s) {
      final metros = d.as(
        LengthUnit.Meter,
        _ubicacionActual!,
        LatLng(s.lat, s.lng),
      );
      return metros <= (_kmAlerta * 1000);
    }).toList();
  }

  bool get hayPendientesCercanos => pendientesCercanos.isNotEmpty;
  bool get hayPendientes         => _pendientes.isNotEmpty;

  /// Distancia en metros al paciente de una solicitud (null si no hay GPS)
  double? distanciaA(Solicitud s) {
    if (_ubicacionActual == null) return null;
    return const Distance().as(
      LengthUnit.Meter, _ubicacionActual!, LatLng(s.lat, s.lng));
  }

  String distanciaTexto(Solicitud s) {
    final m = distanciaA(s);
    if (m == null) return '--';
    return m >= 1000 ? '${(m / 1000).toStringAsFixed(1)} km' : '${m.toInt()} m';
  }

  // ── GPS ───────────────────────────────────────────────────────────────────

  void _iniciarGPS() {
    _gpsSub?.cancel();
    _emisionTimer?.cancel();

    _gpsSub = LocationService.watchLocation().listen(
      (pos) {
        _ubicacionActual = pos;
        notifyListeners();
        _emitirGps(pos); // emite en cada movimiento (≥10 m por el filtro del stream)
      },
      onError: (_) {},
    );

    // Timer de respaldo: emite cada 5 s aunque no haya movimiento
    _emisionTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_ubicacionActual != null) _emitirGps(_ubicacionActual!);
    });

    // Primera posición inmediata
    LocationService.getCurrentLocation().then((pos) {
      if (_ubicacionActual == null) {
        _ubicacionActual = pos;
        notifyListeners();
      }
      _emitirGps(pos);
    });
  }

  void _emitirGps(LatLng pos) {
    if (_ambulanciaId == null) return;
    ParamedicService.emitirUbicacion(ambulanciaId: _ambulanciaId!, pos: pos);
  }

  // ── Turno ─────────────────────────────────────────────────────────────────

  /// Consulta el backend al arrancar la app. Si hay turno activo lo restaura
  /// automáticamente sin que el paramédico tenga que hacer nada.
  Future<void> verificarTurnoActivo(int paramedicoId) async {
    if (_estado != ParamedicEstado.idle) return;
    _loading = true;
    notifyListeners();
    try {
      final turno = await ParamedicService.getTurnoActivo(paramedicoId);
      if (turno != null) {
        final ambulancia = turno['ambulancia'] as Map<String, dynamic>?;
        _turnoId         = turno['id']    as int?;
        _ambulanciaId    = ambulancia?['id']   as int?;
        _ambulanciaPlaca = ambulancia?['placa'] as String?;
        _estado          = ParamedicEstado.enTurno;
        _error           = null;
        _iniciarGPS();
        _iniciarPolling();
      }
    } catch (e) {
      _error = _msg(e);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> iniciarTurno(
      int ambulanciaId, String placa, int paramedicoId) async {
    _loading = true;
    notifyListeners();
    try {
      final turno = await ParamedicService.iniciarTurno(
        paramedicoId: paramedicoId,
        ambulanciaId: ambulanciaId,
      );
      _turnoId       = turno['id'] as int?;
      _ambulanciaId  = ambulanciaId;
      _ambulanciaPlaca = placa;
      _estado        = ParamedicEstado.enTurno;
      _error         = null;
      _iniciarGPS();
      _iniciarPolling();
    } catch (e) {
      _error = _msg(e);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> finalizarTurno() async {
    if (_turnoId == null) return;
    _loading = true;
    notifyListeners();
    try {
      await ParamedicService.finalizarTurno(_turnoId!);
      _turnoId       = null;
      _ambulanciaId  = null;
      _ambulanciaPlaca = null;
      _estado        = ParamedicEstado.idle;
      _pendientes.clear();
      _pollingTimer?.cancel();
      _emisionTimer?.cancel();
      _gpsSub?.cancel();
      _ubicacionActual = null;
      _error           = null;
    } catch (e) {
      _error = _msg(e);
    }
    _loading = false;
    notifyListeners();
  }

  // ── Aceptar / Rechazar ────────────────────────────────────────────────────

  Future<void> aceptarSolicitud(int solicitudId) async {
    if (_ambulanciaId == null) {
      _error = 'Debes iniciar turno con una ambulancia primero.';
      notifyListeners();
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      _solicitudActiva = await ParamedicService.aceptarSolicitud(
        solicitudId : solicitudId,
        ambulanciaId: _ambulanciaId!,
      );

      // Cargar historial médico del paciente usando su usuario_id real
      final usuarioId = _solicitudActiva?.usuarioId;
      if (usuarioId != null) {
        _historialPaciente =
            await ParamedicService.getHistorialPaciente(usuarioId);
      }

      _estado = ParamedicEstado.atendiendoEmergencia;
      _pendientes.removeWhere((s) => s.id == solicitudId);
      _error  = null;
    } catch (e) {
      _error = _msg(e);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> rechazarSolicitud(int solicitudId) async {
    await ParamedicService.rechazarSolicitud(solicitudId);
    _pendientes.removeWhere((s) => s.id == solicitudId);
    notifyListeners();
  }

  // ── Finalizar servicio ────────────────────────────────────────────────────

  Future<bool> finalizarServicio({
    required String estadoPaciente,
    String?         notas,
  }) async {
    if (_solicitudActiva == null) return false;
    _loading = true;
    notifyListeners();
    try {
      await ParamedicService.finalizarServicio(
        solicitudId   : _solicitudActiva!.id,
        estadoPaciente: estadoPaciente,
        notas         : notas,
      );
      // Guardar en historial antes de limpiar el estado
      _historialServicios.add(ServicioCompletado(
        solicitudId   : _solicitudActiva!.id,
        tipoEmergencia: _solicitudActiva!.tipoEmergencia?['nombre'] as String? ?? 'Emergencia',
        nombrePaciente: _solicitudActiva!.nombrePaciente,
        estadoPaciente: estadoPaciente,
        notas         : notas,
        fechaHora     : _solicitudActiva!.fechaHora,
      ));
      _solicitudActiva   = null;
      _historialPaciente = null;
      _estado            = ParamedicEstado.enTurno;
      _error             = null;
      _loading           = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error   = _msg(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Polling de solicitudes pendientes ─────────────────────────────────────

  void _iniciarPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (_estado != ParamedicEstado.enTurno) return;
      try {
        final todas = await ParamedicService.getSolicitudesPendientes();
        // Detectar solicitudes nuevas y generar notificación
        final prevIds = _pendientes.map((s) => s.id).toSet();
        for (final s in todas) {
          if (!prevIds.contains(s.id)) {
            final tipo = s.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';
            _notificaciones.add(NotificacionParamedico(
              titulo   : '🚨 Nueva emergencia',
              cuerpo   : '$tipo — ${s.lat.toStringAsFixed(4)}, ${s.lng.toStringAsFixed(4)}',
              fechaHora: DateTime.now(),
            ));
          }
        }
        _pendientes = todas;
        notifyListeners();
      } catch (_) {}
    });
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _emisionTimer?.cancel();
    _gpsSub?.cancel();
    super.dispose();
  }
}
