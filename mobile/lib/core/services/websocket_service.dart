import 'dart:convert';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../storage/app_storage.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';


class WebSocketService {
  static final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) return;

    try {
      await _pusher.init(
        // Reemplazar con credenciales reales de su .env de Laravel
        apiKey: dotenv.env['PUSHER_APP_KEY']?? '',
        cluster: dotenv.env['PUSHER_CLUSTER'] ?? 'mt1',
        
        // Descomentar y configurar si se utiliza Laravel Reverb o WebSockets local:
        // useTLS: false,
        // host: '10.0.2.2',
        // wsPort: 8080,
        
        onAuthorizer: _onAuthorizer,
      );
      await _pusher.connect();
      _isInitialized = true;
    } catch (e) {
      throw Exception('Fallo al inicializar WebSocket: $e');
    }
  }

  // Interceptor para autorizar canales privados (ej. private-solicitud.{id})
  static Future<dynamic> _onAuthorizer(String channelName, String socketId, dynamic options) async {
    try {
      final token = await AppStorage.getToken();
      if(token == null){
        throw Exception('Token no encontrado. Inicie sesion nuevamente');
      }
      final response = await ApiService.post(
        ApiConstants.broadcastingAuth,
        data: {
          'socket_id': socketId,
          'channel_name': channelName,
        },
      );
      if(response.data is String){
        return jsonDecode(response.data);
      }
      return response.data;
    } catch (e) {
      throw Exception('Autorizacion denegada para canal: $channelName. Detalle: $e');
    }
  }

  /// Suscripción al canal público de tracking (GPS)
  static Future<void> subscribeToTracking(int solicitudId, Function(Map<String, dynamic>) onData) async {
    await init();
    await _pusher.subscribe(
      channelName: 'tracking.$solicitudId',
      onEvent: (event) {
        if (event.eventName == 'ubicacion.actualizada' || event.eventName == '.ubicacion.actualizada') {
          final data = jsonDecode(event.data.toString());
          onData(data as Map<String, dynamic>);
        }
      },
    );
  }

  /// Suscripción al canal privado de actualizaciones de solicitud
  static Future<void> subscribeToSolicitud(int solicitudId, Function(Map<String, dynamic>) onData) async {
    await init();
    // Laravel añade automáticamente el prefijo 'private-' a los PrivateChannel
    await _pusher.subscribe(
      channelName: 'private-solicitud.$solicitudId',
      onEvent: (event) {
        if (event.eventName == 'solicitud.actualizada' || event.eventName == '.solicitud.actualizada') {
          final data = jsonDecode(event.data.toString());
          onData(data as Map<String, dynamic>);
        }
      },
    );
  }

  static Future<void> unsubscribe(String channelName) async {
    await _pusher.unsubscribe(channelName: channelName);
  }
  
  static Future<void> disconnect() async {
    await _pusher.disconnect();
    _isInitialized = false;
  }
}