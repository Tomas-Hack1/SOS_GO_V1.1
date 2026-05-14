import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/solicitud.dart';
import '../../core/providers/paramedic_provider.dart';
import '../../core/services/routing_service.dart';
import 'active_service_screen.dart';
import 'patient_profile_screen.dart';

class EmergencyRequestScreen extends StatefulWidget {
  final Solicitud solicitud;
  const EmergencyRequestScreen({super.key, required this.solicitud});

  @override
  State<EmergencyRequestScreen> createState() => _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState extends State<EmergencyRequestScreen> {
  String  _direccion = 'Obteniendo dirección…';
  String  _eta       = '…';
  bool    _cargandoRuta = false;

  @override
  void initState() {
    super.initState();
    _cargarDireccionYEta();
  }

  Future<void> _cargarDireccionYEta() async {
    // Geocoding inverso
    try {
      final placemarks = await placemarkFromCoordinates(
          widget.solicitud.lat, widget.solicitud.lng);
      if (placemarks.isNotEmpty && mounted) {
        final p = placemarks.first;
        final partes = [
          if (p.street?.isNotEmpty == true) p.street,
          if (p.subLocality?.isNotEmpty == true) p.subLocality,
          if (p.locality?.isNotEmpty == true) p.locality,
        ].whereType<String>().toList();
        setState(() => _direccion = partes.isNotEmpty
            ? partes.join(', ')
            : '${widget.solicitud.lat.toStringAsFixed(4)}, ${widget.solicitud.lng.toStringAsFixed(4)}');
      }
    } catch (_) {
      if (mounted) setState(() => _direccion =
          '${widget.solicitud.lat.toStringAsFixed(4)}, ${widget.solicitud.lng.toStringAsFixed(4)}');
    }

    // ETA vía OSRM — extraer provider antes del gap async
    final paramLoc = context.read<ParamedicProvider>().ubicacionActual;
    if (paramLoc != null && !_cargandoRuta) {
      _cargandoRuta = true;
      try {
        final route = await RoutingService.getRoute(
            paramLoc, LatLng(widget.solicitud.lat, widget.solicitud.lng));
        if (mounted) setState(() => _eta = route?.etaText ?? _eta);
      } catch (_) {
        if (mounted) _estimarEtaSimple(paramLoc);
      }
      _cargandoRuta = false;
    } else if (paramLoc != null) {
      _estimarEtaSimple(paramLoc);
    }
  }

  void _estimarEtaSimple(LatLng paramLoc) {
    final metros = const Distance().as(LengthUnit.Meter,
        paramLoc, LatLng(widget.solicitud.lat, widget.solicitud.lng));
    final mins = (metros / 500).ceil(); // ~30 km/h en ciudad
    setState(() => _eta = '$mins min');
  }

  @override
  Widget build(BuildContext context) {
    final prov       = context.watch<ParamedicProvider>();
    final solicitud  = widget.solicitud;
    final tipoNombre = solicitud.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';
    final patientLat = solicitud.lat;
    final patientLng = solicitud.lng;
    final paramLoc   = prov.ubicacionActual;

    String distancia = '---';
    if (paramLoc != null) {
      final m = const Distance().as(
        LengthUnit.Meter, paramLoc, LatLng(patientLat, patientLng));
      distancia = m >= 1000
          ? '${(m / 1000).toStringAsFixed(1)} km'
          : '${m.toInt()} m';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: const BackButton(color: Colors.white),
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
      ),
      body: Column(
        children: [
          // ── Encabezado ─────────────────────────────────────────
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('SOLICITUD DE EMERGENCIA',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                fontSize: 15, color: AppColors.primary)),
          ),

          // ── Mapa ──────────────────────────────────────────────
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(patientLat, patientLng),
                initialZoom : 14,
              ),
              children: [
                TileLayer(
                  urlTemplate        : 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                  userAgentPackageName: 'com.sosgo.app',
                ),
                // Marcador paciente
                MarkerLayer(markers: [
                  Marker(
                    point: LatLng(patientLat, patientLng),
                    width: 44, height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.2)),
                      child: const Icon(Icons.location_on,
                        color: AppColors.primary, size: 28)),
                  ),
                ]),
                // Marcador paramédico (si tiene GPS)
                if (paramLoc != null)
                  MarkerLayer(markers: [
                    Marker(
                      point: paramLoc,
                      width: 44, height: 44,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.secondary, shape: BoxShape.circle),
                        child: const Icon(Icons.airport_shuttle,
                          color: Colors.white, size: 26)),
                    ),
                  ]),
                // Línea directa paramédico → paciente
                if (paramLoc != null)
                  PolylineLayer(polylines: [
                    Polyline(
                      points     : [paramLoc, LatLng(patientLat, patientLng)],
                      color      : const Color(0xFFE64A19),
                      strokeWidth: 3,
                      isDotted   : true),
                  ]),
              ],
            ),
          ),

          // ── Tarjeta paciente ───────────────────────────────────
          Container(
            margin    : const EdgeInsets.all(12),
            padding   : const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color       : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow   : [
                BoxShadow(
                  color     : Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nombre del paciente
                Row(children: [
                  const Icon(Icons.person, color: AppColors.primary, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(solicitud.nombrePaciente,
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                      fontSize: 15, color: AppColors.primary))),
                  if (prov.historialPaciente != null)
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => PatientProfileScreen(
                          nombrePaciente: solicitud.nombrePaciente,
                          historial     : prov.historialPaciente!,
                          tipoSangre    : solicitud.usuario?['tipo_sangre'] as String?))),
                      child: const Icon(Icons.medical_information,
                        color: AppColors.primary, size: 22)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                        color: Colors.white, size: 14)),
                  ),
                ]),
                const SizedBox(height: 10),

                // Tipo emergencia
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    const Icon(Icons.favorite, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Tipo: $tipoNombre',
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 13))),
                  ]),
                ),
                const SizedBox(height: 12),

                // Distancia y tiempo
                Row(children: [
                  // Dirección del paciente
                  const Icon(Icons.location_on, color: AppColors.primary, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(_direccion,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 12,
                      color: AppColors.textSecondary))),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  const Icon(Icons.map, color: Colors.amber, size: 22),
                  const SizedBox(width: 6),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(distancia,
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                        fontSize: 16)),
                    const Text('DISTANCIA',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 10,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(width: 24),
                  const Icon(Icons.schedule, color: Colors.black45, size: 22),
                  const SizedBox(width: 6),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_eta,
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                        fontSize: 16)),
                    const Text('ETA',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 10,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
                  ]),
                ]),
                const SizedBox(height: 14),

                // Botones
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: prov.loading ? null : () async {
                        await context.read<ParamedicProvider>()
                            .rechazarSolicitud(solicitud.id);
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black54,
                        side   : const BorderSide(color: Colors.black26),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape  : RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                      child: const Text('RECHAZAR',
                        style: TextStyle(
                          fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                          fontSize: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: prov.loading ? null : () async {
                        if (prov.ambulanciaId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text(
                              'Primero inicia un turno con una ambulancia.')));
                          return;
                        }
                        await context.read<ParamedicProvider>()
                            .aceptarSolicitud(solicitud.id);
                        if (context.mounted &&
                            context.read<ParamedicProvider>().solicitudActiva != null) {
                          // Navega al mapa en tiempo real con ruta
                          Navigator.pushReplacement(context,
                            MaterialPageRoute(
                              builder: (_) => const ActiveServiceScreen()));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape  : RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                      child: prov.loading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                        : const Text('ACEPTAR',
                            style: TextStyle(
                              fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                              fontSize: 14)),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
