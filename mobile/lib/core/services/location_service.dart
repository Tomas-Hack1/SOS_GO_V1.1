import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

// Neiva, Huila — coordenadas de respaldo cuando el GPS no está disponible
const _fallbackLat = 2.9273;
const _fallbackLng = -75.2819;

class LocationService {
  static Future<LatLng> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // GPS apagado → devuelve Neiva como fallback para pruebas
      return const LatLng(_fallbackLat, _fallbackLng);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const LatLng(_fallbackLat, _fallbackLng);
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return const LatLng(_fallbackLat, _fallbackLng);
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit      : const Duration(seconds: 5),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      // Timeout o error → intenta con la última posición conocida
      try {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) return LatLng(last.latitude, last.longitude);
      } catch (_) {}
      return const LatLng(_fallbackLat, _fallbackLng);
    }
  }

  static Stream<LatLng> watchLocation() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy      : LocationAccuracy.medium,
        distanceFilter: 10,
      ),
    ).map((pos) => LatLng(pos.latitude, pos.longitude)).handleError((_) {});
  }
}
