import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/solicitud.dart';
import '../models/paramedico.dart';
import '../services/paramedico_service.dart';
import '../services/location_service.dart';
import '../services/websocket_service.dart';

class ParamedicoSolicitudProvider extends ChangeNotifier {
  List<Solicitud> _pendientes   = [];
  Solicitud?      _activa;
  bool            _loading      = false;
  String?         _error;

  StreamSubscription<LatLng>? _gpsSubscription;
  LatLng?                    _ubicacionActual;  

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

        if(estado == 'en_curso' || estado == 'aceptada') {
          _conectarASolicitud(solicitudId);
        } else if(estado == 'finalizada' || estado == 'cancelada') {
          detenerEnvioGPS();
          WebSocketService.unsubscribe('private-solicitud.$solicitudId');
      }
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

  void _conectarASolicitud(int solicitudId) {
    WebSocketService.subscribeToSolicitud(solicitudId, (data) {
      final updated = Solicitud.fromJson(data['solicitud']);
      
      if(_activa?.id == updated.id) {
        _activa = updated;

        if(!updated.estaActiva) {
          detenerEnvioGPS();
          WebSocketService.unsubscribe('private-solicitud.$solicitudId');
        }
      }
      notifyListeners();
    });
  }


  void iniciarEnvioGPS(TurnoActivo turno) {
    _gpsSubscription?.cancel();
    _gpsSubscription = LocationService.watchLocationBackground().listen(
      (LatLng pos) async {
        _ubicacionActual = pos;
        notifyListeners();

        if(turno.ambulanciaPlaca != null) {
          try {
            await ParamedicoService.enviarUbicacion(
              ambulanciaId : turno.id,
              lat          : pos.latitude,
              lng          : pos.longitude,
            );
          } catch (_) {
            
           }
        }
      },
      onError: (error){
        _error = "Error de GPS: $error";
        notifyListeners();
      },
    );
 }
  
  void detenerEnvioGPS() {
    _gpsSubscription?.cancel();
    _gpsSubscription = null;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _gpsSubscription?.cancel();
    WebSocketService.disconnect();
    super.dispose();
  }
}
