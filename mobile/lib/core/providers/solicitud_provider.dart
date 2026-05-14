import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/solicitud.dart';
import '../models/tipo_emergencia.dart';
import '../services/solicitud_service.dart';
import '../services/location_service.dart';

enum SolicitudEstado { idle, cargando, activa, error }

// ── Modelo de notificación in-app ─────────────────────────────────────────────
class NotificacionApp {
  final String   titulo;
  final String   cuerpo;
  final String   estado;
  final DateTime fechaHora;
  bool leida;

  NotificacionApp({
    required this.titulo,
    required this.cuerpo,
    required this.estado,
    required this.fechaHora,
    this.leida = false,
  });

  IconData get icono {
    switch (estado) {
      case 'asignada':  return Icons.check_circle_outline;
      case 'en_camino': return Icons.airport_shuttle;
      case 'en_escena': return Icons.location_on;
      case 'finalizada':return Icons.task_alt;
      case 'cancelada': return Icons.cancel_outlined;
      default:          return Icons.notifications;
    }
  }

  Color get color {
    switch (estado) {
      case 'asignada':  return const Color(0xFF1565C0);
      case 'en_camino': return const Color(0xFFF57C00);
      case 'en_escena': return const Color(0xFF2E7D32);
      case 'finalizada':return const Color(0xFF2E7D32);
      case 'cancelada': return const Color(0xFFD32F2F);
      default:          return const Color(0xFF455A64);
    }
  }
}

class SolicitudProvider extends ChangeNotifier {
  SolicitudEstado      _estado              = SolicitudEstado.idle;
  Solicitud?           _solicitudActiva;
  List<TipoEmergencia> _tipos               = [];
  LatLng?              _ubicacionActual;
  LatLng?              _ubicacionAmbulancia;
  List<Map<String, dynamic>> _ambulancias   = [];
  String?              _error;
  String?              _estadoAnterior;
  final List<NotificacionApp> _notificaciones = [];

  Timer?                       _pollingTimer;
  StreamSubscription<LatLng>?  _gpsSub;

  SolicitudEstado           get estado              => _estado;
  Solicitud?                get solicitudActiva     => _solicitudActiva;
  List<TipoEmergencia>      get tipos               => _tipos;
  LatLng?                   get ubicacionActual     => _ubicacionActual;
  LatLng?                   get ubicacionAmbulancia => _ubicacionAmbulancia;
  List<Map<String, dynamic>> get ambulancias        => _ambulancias;
  String?                   get error               => _error;
  bool                      get estaActiva          =>
      _solicitudActiva != null && _solicitudActiva!.estaActiva;
  List<NotificacionApp>     get notificaciones      =>
      List.unmodifiable(_notificaciones.reversed.toList());
  int                       get noLeidas            =>
      _notificaciones.where((n) => !n.leida).length;

  void marcarTodasLeidas() {
    for (final n in _notificaciones) { n.leida = true; }
    notifyListeners();
  }

  // ── Tipos de emergencia ───────────────────────────────────────────────────

  Future<void> cargarTiposEmergencia() async {
    try {
      _tipos = await SolicitudService.getTiposEmergencia();
      notifyListeners();
    } catch (_) {}
  }

  // ── GPS en tiempo real ────────────────────────────────────────────────────

  Future<void> obtenerUbicacion() async {
    // Primer fix rápido (one-shot)
    try {
      _ubicacionActual = await LocationService.getCurrentLocation();
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }

    // Stream continuo para actualizar en tiempo real
    _gpsSub?.cancel();
    _gpsSub = LocationService.watchLocation().listen(
      (pos) {
        _ubicacionActual = pos;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  // ── Ambulancias disponibles para el mapa ──────────────────────────────────

  Future<void> cargarAmbulanciaDisponibles() async {
    final lista = await SolicitudService.getAmbulanciaDisponibles();
    _ambulancias = lista;
    notifyListeners();
  }

  // ── Enviar SOS ────────────────────────────────────────────────────────────

  Future<bool> enviarSOS({
    required int    usuarioId,
    required int    tipoEmergenciaId,
    String?         notas,
    bool            esParaOtro = false,
  }) async {
    if (_ubicacionActual == null) {
      _error = 'No se pudo obtener tu ubicación. Activa el GPS e intenta de nuevo.';
      notifyListeners();
      return false;
    }

    _estado = SolicitudEstado.cargando;
    _error  = null;
    notifyListeners();

    try {
      _solicitudActiva = await SolicitudService.crearSolicitud(
        usuarioId        : usuarioId,
        tipoEmergenciaId : tipoEmergenciaId,
        lat              : _ubicacionActual!.latitude,
        lng              : _ubicacionActual!.longitude,
        notas            : notas,
        esParaOtro       : esParaOtro,
      );
      _estado = SolicitudEstado.activa;
      notifyListeners();
      _iniciarPolling();
      return true;
    } catch (e) {
      _error  = e.toString().replaceFirst('Exception: ', '');
      _estado = SolicitudEstado.idle;
      notifyListeners();
      return false;
    }
  }

  // ── Polling de estado + ubicación ambulancia ──────────────────────────────

  void _iniciarPolling() {
    _pollingTimer?.cancel();
    _estadoAnterior = _solicitudActiva?.estadoActual;
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (_solicitudActiva == null) return;
      try {
        final updated = await SolicitudService.getSolicitud(_solicitudActiva!.id);

        // Detectar cambio de estado y generar notificación
        if (_estadoAnterior != null &&
            updated.estadoActual != _estadoAnterior) {
          _agregarNotificacion(updated.estadoActual);
        }
        _estadoAnterior  = updated.estadoActual;
        _solicitudActiva = updated;

        // Obtener posición GPS de la ambulancia asignada
        final ambId = updated.ambulancia?['id'] as int?;
        if (ambId != null) {
          final pos = await SolicitudService.getUbicacionAmbulancia(ambId);
          if (pos != null) _ubicacionAmbulancia = pos;
        }

        // Si terminó, detener polling
        if (!updated.estaActiva) {
          _pollingTimer?.cancel();
          _ubicacionAmbulancia = null;
          if (updated.estadoActual == 'finalizada' ||
              updated.estadoActual == 'cancelada') {
            _solicitudActiva = null;
            _estado          = SolicitudEstado.idle;
            _estadoAnterior  = null;
          }
        }

        notifyListeners();
      } catch (_) {}
    });
  }

  void _agregarNotificacion(String nuevoEstado) {
    const Map<String, List<String>> msgs = {
      'asignada' : ['Solicitud aceptada 🚑', 'Un paramédico ha aceptado tu llamada de emergencia.'],
      'en_camino': ['Paramédico en camino 🛣️', 'La ambulancia se dirige a tu ubicación.'],
      'en_escena': ['Paramédico llegó 📍', 'La ambulancia ha llegado a tu ubicación.'],
      'finalizada':['Servicio completado ✅', 'El servicio de emergencia ha finalizado correctamente.'],
      'cancelada' :['Solicitud cancelada ❌', 'La solicitud de emergencia fue cancelada.'],
    };
    final datos = msgs[nuevoEstado];
    if (datos == null) return;
    _notificaciones.add(NotificacionApp(
      titulo   : datos[0],
      cuerpo   : datos[1],
      estado   : nuevoEstado,
      fechaHora: DateTime.now(),
    ));
  }

  // ── Cancelar ──────────────────────────────────────────────────────────────

  Future<void> cancelarSolicitud() async {
    if (_solicitudActiva == null) return;
    try {
      await SolicitudService.cancelar(_solicitudActiva!.id);
      _pollingTimer?.cancel();
      _solicitudActiva     = null;
      _ubicacionAmbulancia = null;
      _estado              = SolicitudEstado.idle;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _gpsSub?.cancel();
    super.dispose();
  }
}
