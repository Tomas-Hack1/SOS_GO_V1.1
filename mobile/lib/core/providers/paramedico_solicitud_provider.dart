import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/solicitud.dart';
import '../models/paramedico.dart';
import '../services/paramedico_service.dart';
import '../services/location_service.dart';

class ParamedicoSolicitudProvider extends ChangeNotifier {
  List<Solicitud> _pendientes   = [];
  Solicitud?      _activa;
  bool            _loading      = false;
  String?         _error;
  Timer?          _gpsTimer;
  LatLng?         _ubicacionActual;

  List<Solicitud> get pendientes      => _pendientes;
  Solicitud?      get activa          => _activa;
  bool            get loading         => _loading;
  String?         get error           => _error;
  LatLng?         get ubicacionActual => _ubicacionActual;

  Future<void> cargarPendientes() async {
    _loading = true;
    _error   = null;
    notifyListeners();
    try {
      _pendientes = await ParamedicoService.getSolicitudesPendientes();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> actualizarEstado(int solicitudId, String estado) async {
    try {
      await ParamedicoService.actualizarEstado(solicitudId, estado);
      if (_activa?.id == solicitudId) {
        _activa = await ParamedicoService.getSolicitud(solicitudId);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void seleccionarSolicitud(Solicitud s) {
    _activa = s;
    notifyListeners();
  }

  void iniciarEnvioGPS(TurnoActivo turno) {
    _gpsTimer?.cancel();
    _gpsTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      try {
        final pos = await LocationService.getCurrentLocation();
        _ubicacionActual = pos;
        if (turno.ambulanciaPlaca != null) {
          await ParamedicoService.enviarUbicacion(
            ambulanciaId: turno.id,
            lat         : pos.latitude,
            lng         : pos.longitude,
          );
        }
        notifyListeners();
      } catch (_) {}
    });
  }

  void detenerEnvioGPS() {
    _gpsTimer?.cancel();
    _gpsTimer = null;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _gpsTimer?.cancel();
    super.dispose();
  }
}
