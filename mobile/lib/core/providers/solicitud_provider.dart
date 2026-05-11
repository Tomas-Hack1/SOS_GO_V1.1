import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/solicitud.dart';
import '../models/tipo_emergencia.dart';
import '../services/solicitud_service.dart';
import '../services/location_service.dart';
import '../services/websocket_service.dart';

enum SolicitudEstado { idle, cargando, activa, error }

class SolicitudProvider extends ChangeNotifier {
  SolicitudEstado  _estado          = SolicitudEstado.idle;
  Solicitud?       _solicitudActiva;
  List<TipoEmergencia> _tipos       = [];
  LatLng?          _ubicacionActual;
  LatLng?          _ubicacionAmbulancia;
  String?          _error;
  bool             _cargandoTipos   = false;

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

     _conectarASolicitud(_solicitudActiva!.id);
      return true;
      
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _estado = SolicitudEstado.idle;
      notifyListeners();
      return false;
    }
  }

  void _conectarASolicitud(int solicitudId)  {
    WebSocketService.subscribeToSolicitud(solicitudId, (data) {
      final updated = Solicitud.fromJson(data['solicitud']);
      _solicitudActiva = updated;

      if(!updated.estaActiva) {
        if(updated.estadoActual == 'finalizada' || updated.estadoActual == 'cancelada') {
          _estado = SolicitudEstado.idle;
          WebSocketService.unsubscribe('private-solicitud.$solicitudId');
          WebSocketService.unsubscribe('tracking.$solicitudId');
        }
        }
        notifyListeners();
      });

      WebSocketService.subscribeToTracking(solicitudId, (data) {
      final lat = (data['lat'] as num).toDouble();
      final lng = (data['lng'] as num).toDouble();
      _ubicacionAmbulancia = LatLng(lat, lng);
      notifyListeners();
    });


    }


  Future<void> cancelarSolicitud() async {
    if (_solicitudActiva == null) return;
    try {
      final id = _solicitudActiva!.id;
      await SolicitudService.cancelar(id);

      WebSocketService.unsubscribe('private-solicitud.$id');
      WebSocketService.unsubscribe('tracking.$id');
      _solicitudActiva = null;
      _ubicacionAmbulancia = null;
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
    WebSocketService.disconnect();
    super.dispose();
  }
}
