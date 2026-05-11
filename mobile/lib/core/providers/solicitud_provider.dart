import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/solicitud.dart';
import '../models/tipo_emergencia.dart';
import '../services/solicitud_service.dart';
import '../services/location_service.dart';

enum SolicitudEstado { idle, cargando, activa, error }

class SolicitudProvider extends ChangeNotifier {
  SolicitudEstado  _estado          = SolicitudEstado.idle;
  Solicitud?       _solicitudActiva;
  List<TipoEmergencia> _tipos       = [];
  LatLng?          _ubicacionActual;
  LatLng?          _ubicacionAmbulancia;
  String?          _error;
  bool             _cargandoTipos   = false;
  Timer?           _pollingTimer;

  SolicitudEstado      get estado             => _estado;
  Solicitud?           get solicitudActiva    => _solicitudActiva;
  List<TipoEmergencia> get tipos              => _tipos;
  LatLng?              get ubicacionActual    => _ubicacionActual;
  LatLng?              get ubicacionAmbulancia=> _ubicacionAmbulancia;
  String?              get error              => _error;
  bool                 get cargandoTipos      => _cargandoTipos;

  Future<void> cargarTiposEmergencia() async {
    _cargandoTipos = true;
    notifyListeners();
    try {
      _tipos = await SolicitudService.getTiposEmergencia();
    } catch (e) {
      _error = 'No se pudo conectar al servidor. Verifica tu conexión.';
    }
    _cargandoTipos = false;
    notifyListeners();
  }

  Future<void> obtenerUbicacion() async {
    try {
      _ubicacionActual = await LocationService.getCurrentLocation();
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> enviarSOS({
    required int    usuarioId,
    required int    tipoEmergenciaId,
    String?         notas,
    bool            esParaOtro = false,
  }) async {
    if (_ubicacionActual == null) {
      _error = 'No se pudo obtener tu ubicacion. Intenta de nuevo.';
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

      // Polling cada 10 segundos para actualizar el estado
      _iniciarPolling();
      return true;
    } catch (e) {
      _error  = e.toString().replaceFirst('Exception: ', '');
      _estado = SolicitudEstado.idle;
      notifyListeners();
      return false;
    }
  }

  void _iniciarPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      if (_solicitudActiva == null) return;
      try {
        final updated = await SolicitudService.getSolicitud(_solicitudActiva!.id);
        _solicitudActiva = updated;

        // Si ya fue finalizada o cancelada, detener polling
        if (!updated.estaActiva) {
          _pollingTimer?.cancel();
          if (updated.estadoActual == 'finalizada') {
            _estado = SolicitudEstado.idle;
          }
        }
        notifyListeners();
      } catch (_) {}
    });
  }

  Future<void> cancelarSolicitud() async {
    if (_solicitudActiva == null) return;
    try {
      await SolicitudService.cancelar(_solicitudActiva!.id);
      _pollingTimer?.cancel();
      _solicitudActiva = null;
      _estado          = SolicitudEstado.idle;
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
    super.dispose();
  }
}
