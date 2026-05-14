import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/solicitud_provider.dart';
import '../../core/services/routing_service.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final _mapCtrl = MapController();

  RouteInfo? _route;
  LatLng?    _lastAmbLoc; // para saber cuándo recalcular ruta
  bool       _fetchingRoute = false;

  @override
  void dispose() {
    _mapCtrl.dispose();
    super.dispose();
  }

  int _paso(String estado) {
    switch (estado) {
      case 'asignada':  return 0;
      case 'en_camino': return 1;
      case 'en_escena': return 2;
      default:          return 0;
    }
  }

  Future<void> _fetchRoute(LatLng from, LatLng to) async {
    if (_fetchingRoute) return;
    if (!RoutingService.shouldRecalculate(_lastAmbLoc, from)) return;
    _fetchingRoute = true;
    final r = await RoutingService.getRoute(from, to);
    if (mounted) {
      setState(() {
        _route       = r;
        _lastAmbLoc  = from;
        _fetchingRoute = false;
      });
    } else {
      _fetchingRoute = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov      = context.watch<SolicitudProvider>();
    final solicitud = prov.solicitudActiva;

    // Auto-pop cuando el servicio finaliza o se cancela
    if (solicitud == null || !solicitud.estaActiva) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final paso       = _paso(solicitud.estadoActual);
    final userLatLng = prov.ubicacionActual ?? LatLng(solicitud.lat, solicitud.lng);
    final ambLatLng  = prov.ubicacionAmbulancia;
    final ambulancia = solicitud.ambulancia;
    final minutos    = _route?.etaText ?? '${solicitud.tiempoEstimado ?? '--'} min';

    // Calcular ruta cuando la ambulancia se mueve
    if (ambLatLng != null) {
      _fetchRoute(ambLatLng, userLatLng);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _ProgressBar(paso: paso),

          // ── Mapa ────────────────────────────────────────────────
          Expanded(
            child: Stack(children: [
              FlutterMap(
                mapController: _mapCtrl,
                options: MapOptions(
                  initialCenter: userLatLng,
                  initialZoom : 14,
                ),
                children: [
                  TileLayer(
                    urlTemplate        : 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                    userAgentPackageName: 'com.sosgo.app',
                  ),

                  // ── Ruta OSRM ──────────────────────────────────
                  if (_route != null && _route!.points.length > 1)
                    PolylineLayer(polylines: [
                      Polyline(
                        points     : _route!.points,
                        color      : const Color(0xFFE64A19),
                        strokeWidth: 4,
                      ),
                    ]),

                  // ── Sin ruta: línea recta ───────────────────────
                  if (_route == null && ambLatLng != null)
                    PolylineLayer(polylines: [
                      Polyline(
                        points     : [ambLatLng, userLatLng],
                        color      : AppColors.secondary.withValues(alpha: 0.6),
                        strokeWidth: 2.5,
                        isDotted   : true,
                      ),
                    ]),

                  // ── Marcadores ─────────────────────────────────
                  MarkerLayer(markers: [
                    Marker(
                      point: userLatLng,
                      width: 44, height: 44,
                      child: _UserPin(),
                    ),
                  ]),
                  if (ambLatLng != null)
                    MarkerLayer(markers: [
                      Marker(
                        point: ambLatLng,
                        width: 60, height: 44,
                        child: _AmbulancePin(
                          etaText: _route?.etaText ?? '…'),
                      ),
                    ]),
                ],
              ),

              // Botón centrar mapa
              Positioned(
                top: 12, right: 12,
                child: FloatingActionButton.small(
                  heroTag       : 'center_map',
                  backgroundColor: Colors.white,
                  onPressed     : () {
                    if (ambLatLng != null && prov.ubicacionActual != null) {
                      // Centrar entre usuario y ambulancia
                      final midLat = (ambLatLng.latitude + userLatLng.latitude) / 2;
                      final midLng = (ambLatLng.longitude + userLatLng.longitude) / 2;
                      _mapCtrl.move(LatLng(midLat, midLng), 13);
                    } else {
                      _mapCtrl.move(userLatLng, 15);
                    }
                  },
                  child: const Icon(Icons.center_focus_strong,
                    color: AppColors.primary),
                ),
              ),

              // Banner "esperando paramédico"
              if (ambulancia == null)
                Positioned(
                  top: 12, left: 12, right: 60,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color       : Colors.orange.shade700,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(children: [
                      SizedBox(width: 14, height: 14,
                        child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2)),
                      SizedBox(width: 8),
                      Expanded(child: Text('Buscando paramédico…',
                        style: TextStyle(
                          fontFamily: 'Poppins', color: Colors.white,
                          fontSize: 12, fontWeight: FontWeight.w600))),
                    ]),
                  ),
                ),
            ]),
          ),

          // ── Tarjeta inferior ─────────────────────────────────
          _InfoCard(
            etaText  : minutos,
            ambulancia: ambulancia,
            routeInfo: _route,
            notas    : solicitud.notas,
            onCancelar: _confirmarCancelacion,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarCancelacion() async {
    final prov = context.read<SolicitudProvider>();
    final nav  = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title  : const Text('Cancelar solicitud'),
        content: const Text('¿Deseas cancelar la ambulancia?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar',
              style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok == true) {
      await prov.cancelarSolicitud();
      nav.pop();
    }
  }

  AppBar _buildAppBar() => AppBar(
    backgroundColor: AppColors.primary,
    title: RichText(
      text: const TextSpan(children: [
        TextSpan(text: 'SOS',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w900,
            fontSize: 20, color: Colors.white)),
        TextSpan(text: ' Go',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w900,
            fontSize: 20, color: Color(0xFF76C442))),
      ]),
    ),
    leading: IconButton(
      icon     : const Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () => Navigator.of(context).pop()),
    actions: const [
      Icon(Icons.notifications_none, color: Colors.white),
      SizedBox(width: 8),
      Icon(Icons.share, color: Colors.white),
      SizedBox(width: 12),
    ],
  );
}

// ── Barra de progreso ─────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final int paso;
  const _ProgressBar({required this.paso});

  static const _steps  = ['SOLICITUD\nAPROBADA', 'ENCAMINO', 'CERCA\nDE TI'];
  static const _colors = [AppColors.primary, AppColors.warning, AppColors.success];

  @override
  Widget build(BuildContext context) {
    return Container(
      color  : Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child  : Row(
        children: List.generate(_steps.length, (i) {
          final active   = i <= paso;
          final dotColor = active ? _colors[i] : AppColors.divider;
          return Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                if (i > 0)
                  Expanded(child: Container(
                    height: 3,
                    color: i <= paso ? _colors[i] : AppColors.divider)),
                Container(
                  width: 18, height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, color: dotColor)),
                if (i < _steps.length - 1)
                  Expanded(child: Container(
                    height: 3,
                    color: i < paso ? _colors[i + 1] : AppColors.divider)),
              ]),
              const SizedBox(height: 6),
              Text(_steps[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 9,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  color     : active ? _colors[i] : AppColors.textHint,
                  letterSpacing: 0.5)),
            ]),
          );
        }),
      ),
    );
  }
}

// ── Tarjeta inferior ──────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final String                  etaText;
  final Map<String, dynamic>?   ambulancia;
  final RouteInfo?              routeInfo;
  final String?                 notas;
  final VoidCallback            onCancelar;

  const _InfoCard({
    required this.etaText,
    required this.ambulancia,
    required this.routeInfo,
    required this.notas,
    required this.onCancelar,
  });

  @override
  Widget build(BuildContext context) {
    final nombre = ambulancia?['paramedico']?['nombre'] as String?
        ?? (ambulancia != null ? 'Paramédico asignado' : 'Buscando paramédico…');
    final placa  = ambulancia?['placa'] as String? ?? '---';
    final tipo   = (ambulancia?['tipo'] as Map<String, dynamic>?)?['nombre']
        as String? ?? 'SVB';

    return Container(
      margin    : const EdgeInsets.all(12),
      padding   : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color       : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow   : [
          BoxShadow(
            color     : Colors.black.withValues(alpha: 0.10),
            blurRadius: 12, offset: const Offset(0, -2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Encabezado ────────────────────────────────────────
          Row(children: [
            Text('LLEGADA APOX $etaText',
              style: const TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                fontSize: 14, color: AppColors.primary)),
            const Spacer(),
            GestureDetector(
              onTap: onCancelar,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ]),

          // Distancia si viene de OSRM
          if (routeInfo != null && routeInfo!.distanceM > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('Distancia: ${routeInfo!.distanceText}',
                style: const TextStyle(
                  fontFamily: 'Poppins', fontSize: 11,
                  color: AppColors.textSecondary)),
            ),

          const SizedBox(height: 12),

          // ── Paramédico ───────────────────────────────────────
          Row(children: [
            CircleAvatar(
              radius         : 22,
              backgroundColor: AppColors.divider,
              child          : const Icon(Icons.person,
                color: Colors.white54, size: 24)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre,
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                    fontSize: 14)),
                Text('Placa: $placa  •  Tipo: $tipo',
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 11,
                    color: AppColors.textSecondary)),
              ],
            )),
          ]),
          const SizedBox(height: 10),

          // ── Botón control de viaje ───────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8)),
            child: const Center(child: Text('Control de Viaje',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600, fontSize: 13))),
          ),
          const SizedBox(height: 10),

          // ── Info vehículo ────────────────────────────────────
          Row(children: [
            const Icon(Icons.map, color: Colors.amber, size: 20),
            const SizedBox(width: 6),
            const Expanded(child: Text('Ubicación de Destino:\nTu ubicación actual',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 11))),
            const SizedBox(width: 8),
            const Icon(Icons.airport_shuttle, color: AppColors.primary, size: 20),
            const SizedBox(width: 6),
            Expanded(child: Text('Ambulancia $tipo\nPlaca: $placa',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 11))),
          ]),

          // ── Notas ────────────────────────────────────────────
          if (notas != null && notas!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding   : const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color       : AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(4)),
                  child: const Text('Notas:',
                    style: TextStyle(
                      fontFamily: 'Poppins', color: Colors.white,
                      fontWeight: FontWeight.w700, fontSize: 11))),
                const SizedBox(width: 8),
                Expanded(child: Text('"$notas"',
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 12))),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Marcadores ────────────────────────────────────────────────────────────────

class _UserPin extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(alignment: Alignment.center, children: [
    Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: 0.15))),
    Container(
      width: 20, height: 20,
      decoration: const BoxDecoration(
        shape: BoxShape.circle, color: AppColors.primary),
      child: const Icon(Icons.person, color: Colors.white, size: 12)),
  ]);
}

class _AmbulancePin extends StatelessWidget {
  final String etaText;
  const _AmbulancePin({required this.etaText});

  @override
  Widget build(BuildContext context) => Container(
    padding   : const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color       : const Color(0xFFE64A19),
      borderRadius: BorderRadius.circular(20),
      boxShadow   : [
        BoxShadow(
          color     : const Color(0xFFE64A19).withValues(alpha: 0.4),
          blurRadius: 8),
      ]),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.airport_shuttle, color: Colors.white, size: 16),
      const SizedBox(width: 4),
      Text(etaText,
        style: const TextStyle(
          fontFamily: 'Poppins', color: Colors.white,
          fontWeight: FontWeight.w800, fontSize: 11)),
    ]),
  );
}
