import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// Servicio de enrutamiento usando OSRM (OpenStreetMap Routing Machine)
/// No requiere API key — usa el servidor de demostración gratuito.
/// Para producción puedes self-hostear OSRM: https://project-osrm.org
class RoutingService {
  static final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
  ));

  /// Obtiene la ruta entre dos puntos.
  /// Devuelve [RouteInfo] con la polyline y metadatos, o null si falla.
  static Future<RouteInfo?> getRoute(LatLng from, LatLng to) async {
    try {
      // OSRM requiere coordenadas en formato lng,lat (invertido respecto a LatLng)
      final url =
          'https://router.project-osrm.org/route/v1/driving/'
          '${from.longitude},${from.latitude};'
          '${to.longitude},${to.latitude}'
          '?overview=full&geometries=geojson&steps=false';

      final res = await _dio.get(url);

      if (res.data['code'] != 'Ok') return _fallback(from, to);

      final route  = res.data['routes'][0] as Map<String, dynamic>;
      final coords = (route['geometry']['coordinates'] as List);

      return RouteInfo(
        points     : coords
            .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
            .toList(),
        durationSec: (route['duration'] as num).toInt(),
        distanceM  : (route['distance'] as num).toInt(),
      );
    } on DioException {
      return _fallback(from, to);
    } catch (_) {
      return _fallback(from, to);
    }
  }

  /// Recalcula la ruta solo si el origen se movió más de [thresholdM] metros
  static bool shouldRecalculate(
    LatLng? oldFrom,
    LatLng  newFrom, {
    double thresholdM = 100,
  }) {
    if (oldFrom == null) return true;
    return const Distance().as(LengthUnit.Meter, oldFrom, newFrom) > thresholdM;
  }

  // Fallback: línea recta entre los dos puntos
  static RouteInfo _fallback(LatLng from, LatLng to) => RouteInfo(
    points     : [from, to],
    durationSec: 0,
    distanceM  : const Distance().as(LengthUnit.Meter, from, to).toInt(),
  );
}

/// Resultado de una consulta de ruta
class RouteInfo {
  final List<LatLng> points;
  final int          durationSec;
  final int          distanceM;

  const RouteInfo({
    required this.points,
    required this.durationSec,
    required this.distanceM,
  });

  String get etaText {
    if (durationSec == 0) return '--';
    final min = (durationSec / 60).round();
    if (min < 1) return '< 1 min';
    return '$min min';
  }

  String get distanceText {
    if (distanceM == 0) return '--';
    if (distanceM >= 1000) {
      return '${(distanceM / 1000).toStringAsFixed(1)} km';
    }
    return '$distanceM m';
  }
}
