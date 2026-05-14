import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/paramedic_provider.dart';
import '../../core/services/routing_service.dart';
import 'patient_profile_screen.dart';

/// Pantalla del paramédico en servicio activo:
/// Mapa en tiempo real con ruta OSRM hacia el paciente + controles de servicio.
class ActiveServiceScreen extends StatefulWidget {
  const ActiveServiceScreen({super.key});

  @override
  State<ActiveServiceScreen> createState() => _ActiveServiceScreenState();
}

class _ActiveServiceScreenState extends State<ActiveServiceScreen> {
  final _mapCtrl       = MapController();
  RouteInfo?  _route;
  LatLng?     _lastParamLoc;
  bool        _fetchingRoute  = false;
  String?     _estadoPaciente;
  final _notasCtrl = TextEditingController();
  bool _sheetExpanded  = false;
  bool _finalizando    = false;
  bool _autoFollow     = true;  // sigue al paramédico como Waze
  double _zoomActual   = 16.5;  // zoom más cercano que el default

  @override
  void dispose() {
    _mapCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchRoute(LatLng from, LatLng to) async {
    // Auto-follow Waze: centrar el mapa en el paramédico cada vez que se mueve
    if (_autoFollow) {
      _mapCtrl.move(from, _zoomActual);
    }
    if (_fetchingRoute) return;
    if (!RoutingService.shouldRecalculate(_lastParamLoc, from)) return;
    _fetchingRoute = true;
    final r = await RoutingService.getRoute(from, to);
    if (mounted) {
      setState(() {
        _route         = r;
        _lastParamLoc  = from;
        _fetchingRoute = false;
      });
    } else {
      _fetchingRoute = false;
    }
  }

  void _toggleAutoFollow() => setState(() => _autoFollow = !_autoFollow);

  Future<void> _finalizar() async {
    if (_estadoPaciente == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Selecciona el estado del paciente',
          style: TextStyle(fontFamily: 'Poppins'))));
      return;
    }
    setState(() => _finalizando = true);
    final prov = context.read<ParamedicProvider>();
    final ok   = await prov.finalizarServicio(
      estadoPaciente: _estadoPaciente!,
      notas         : _notasCtrl.text.isEmpty ? null : _notasCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      await _mostrarDialogoExito();
      if (mounted) Navigator.of(context).pop();
    } else {
      setState(() => _finalizando = false);
      if (prov.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(prov.error!,
            style: const TextStyle(fontFamily: 'Poppins')),
          backgroundColor: AppColors.error));
        prov.clearError();
      }
    }
  }

  Future<void> _mostrarDialogoExito() async {
    final color = _estadoPaciente == 'estable'
        ? AppColors.success
        : _estadoPaciente == 'critico'
            ? AppColors.warning
            : AppColors.error;
    final icono = _estadoPaciente == 'estable'
        ? Icons.check_circle
        : _estadoPaciente == 'critico'
            ? Icons.warning_amber_rounded
            : Icons.cancel;
    await showDialog(
      context          : context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(children: [
              Icon(icono, color: Colors.white, size: 52),
              const SizedBox(height: 8),
              const Text('Servicio Completado',
                style: TextStyle(fontFamily: 'Poppins',
                  color: Colors.white, fontWeight: FontWeight.w800,
                  fontSize: 18)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Text('Estado del paciente: ${_estadoPaciente!.toUpperCase()}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: 14, color: color)),
              if (_notasCtrl.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('"${_notasCtrl.text}"',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 12,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic)),
              ],
              const SizedBox(height: 16),
              const Text('El servicio quedó registrado en tu historial.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.textSecondary)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
                child: const Text('Volver al mapa',
                  style: TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov      = context.watch<ParamedicProvider>();
    final solicitud = prov.solicitudActiva;
    final paramedic = context.watch<AuthProvider>().usuario;

    if (solicitud == null && !_finalizando) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()));
    }
    if (solicitud == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()));
    }

    final paramLoc      = prov.ubicacionActual;
    final patientLoc    = LatLng(solicitud.lat, solicitud.lng);
    final tipoNombre     = solicitud.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';
    final nombrePaciente = solicitud.nombrePaciente;
    final notas          = solicitud.notas; // notas adicionales del usuario al crear el SOS

    // Recalcula la ruta cuando el paramédico se mueve
    if (paramLoc != null) {
      _fetchRoute(paramLoc, patientLoc);
    }

    // Centrar mapa inicialmente
    final mapCenter = paramLoc ?? patientLoc;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: const BackButton(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nombrePaciente,
              style: const TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                fontSize: 16, color: Colors.white)),
            Text(tipoNombre,
              style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 11,
                color: Colors.white70)),
          ],
        ),
        actions: [
          // Ver historial del paciente
          if (prov.historialPaciente != null)
            IconButton(
              icon    : const Icon(Icons.medical_information, color: Colors.white),
              tooltip : 'Historial del paciente',
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => PatientProfileScreen(
                  nombrePaciente: nombrePaciente,
                  historial     : prov.historialPaciente!,
                  tipoSangre    : solicitud.usuario?['tipo_sangre'] as String?,
                ))),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          // ── MAPA ──────────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapCtrl,
            options: MapOptions(
              initialCenter: mapCenter,
              initialZoom : _zoomActual,
              onPositionChanged: (_, __) {
                // Si el usuario mueve el mapa manualmente, desactiva auto-follow
                if (_autoFollow) setState(() => _autoFollow = false);
              },
            ),
            children: [
              TileLayer(
                urlTemplate        : 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                userAgentPackageName: 'com.sosgo.app',
              ),

              // ── Ruta OSRM ──────────────────────────────────────────────
              if (_route != null && _route!.points.length > 1) ...[
                // Sombra de ruta
                PolylineLayer(polylines: [
                  Polyline(
                    points     : _route!.points,
                    color      : Colors.black.withValues(alpha: 0.25),
                    strokeWidth: 7),
                ]),
                // Ruta principal
                PolylineLayer(polylines: [
                  Polyline(
                    points     : _route!.points,
                    color      : const Color(0xFF1565C0),
                    strokeWidth: 5),
                ]),
                // Ruta con guiones al frente
                PolylineLayer(polylines: [
                  Polyline(
                    points     : _route!.points,
                    color      : Colors.white.withValues(alpha: 0.4),
                    strokeWidth: 2,
                    isDotted   : true),
                ]),
              ],

              // Línea recta mientras se carga la ruta
              if (_route == null && paramLoc != null)
                PolylineLayer(polylines: [
                  Polyline(
                    points     : [paramLoc, patientLoc],
                    color      : AppColors.secondary.withValues(alpha: 0.5),
                    strokeWidth: 2.5,
                    isDotted   : true),
                ]),

              // ── Marcador paramédico ─────────────────────────────────────
              if (paramLoc != null)
                MarkerLayer(markers: [
                  Marker(
                    point: paramLoc,
                    width: 50, height: 50,
                    child: _ParamedicPin(),
                  ),
                ]),

              // ── Marcador paciente ───────────────────────────────────────
              MarkerLayer(markers: [
                Marker(
                  point: patientLoc,
                  width: 50, height: 60,
                  child: _PatientPin(tipoNombre: tipoNombre),
                ),
              ]),
            ],
          ),

          // ── Overlay info ruta (superior) ───────────────────────────────
          if (_route != null)
            Positioned(
              top: 10, left: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color       : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow   : [
                    BoxShadow(
                      color     : Colors.black.withValues(alpha: 0.15),
                      blurRadius: 8),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _RouteMetric(
                      icon : Icons.schedule,
                      label: 'ETA',
                      value: _route!.etaText,
                      color: AppColors.primary),
                    Container(width: 1, height: 30, color: AppColors.divider),
                    _RouteMetric(
                      icon : Icons.straighten,
                      label: 'Distancia',
                      value: _route!.distanceText,
                      color: AppColors.secondary),
                    Container(width: 1, height: 30, color: AppColors.divider),
                    _RouteMetric(
                      icon : Icons.local_hospital,
                      label: 'Emergencia',
                      value: tipoNombre.split(' ').take(2).join(' '),
                      color: AppColors.warning),
                  ],
                ),
              ),
            ),

          // ── FAB centrar ────────────────────────────────────────────────
          Positioned(
            right: 12,
            bottom: _sheetExpanded ? 380 : 260,
            child: Column(
              children: [
                // Centrar en paramédico
                // Botón auto-follow (Waze) — azul cuando activo
                FloatingActionButton.small(
                  heroTag        : 'auto_follow',
                  backgroundColor: _autoFollow
                      ? AppColors.secondary : Colors.white,
                  onPressed      : _toggleAutoFollow,
                  child: Icon(
                    _autoFollow
                        ? Icons.navigation : Icons.navigation_outlined,
                    color: _autoFollow ? Colors.white : AppColors.secondary,
                    size: 20)),
                const SizedBox(height: 8),
                // Centrar en paramédico
                FloatingActionButton.small(
                  heroTag       : 'center_param',
                  backgroundColor: Colors.white,
                  onPressed     : () {
                    if (paramLoc != null) {
                      _mapCtrl.move(paramLoc, _zoomActual);
                      setState(() => _autoFollow = true);
                    }
                  },
                  child: const Icon(Icons.my_location,
                    color: AppColors.secondary, size: 20)),
                const SizedBox(height: 8),
                // Centrar en paciente
                FloatingActionButton.small(
                  heroTag       : 'center_patient',
                  backgroundColor: Colors.white,
                  onPressed     : () {
                    _mapCtrl.move(patientLoc, 15);
                    setState(() => _autoFollow = false);
                  },
                  child: const Icon(Icons.location_on,
                    color: AppColors.primary, size: 20)),
              ],
            ),
          ),

          // ── BOTTOM SHEET con controles ─────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: GestureDetector(
              onVerticalDragEnd: (d) {
                setState(() {
                  _sheetExpanded = d.primaryVelocity != null &&
                      d.primaryVelocity! < 0;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve    : Curves.easeInOut,
                height   : _sheetExpanded ? 390 : 250,
                decoration: const BoxDecoration(
                  color       : Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow   : [
                    BoxShadow(
                      color: Colors.black26, blurRadius: 12,
                      offset: Offset(0, -2)),
                  ],
                ),
                child: Column(children: [
                  // Handle
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 6),
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(2))),
                  ),

                  // ── Estado del paciente ───────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Notas del usuario al crear el SOS
                        if (notas != null && notas.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.warning.withValues(alpha: 0.4))),
                            child: Row(children: [
                              const Icon(Icons.info_outline,
                                  color: AppColors.warning, size: 16),
                              const SizedBox(width: 8),
                              Expanded(child: Text(notas,
                                style: const TextStyle(
                                  fontFamily: 'Poppins', fontSize: 12,
                                  color: AppColors.textPrimary))),
                            ]),
                          ),
                        Row(children: [
                          const Text('Estado del paciente:',
                            style: TextStyle(
                              fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                              fontSize: 14)),
                          const Spacer(),
                          Text(paramedic?.nombreCompleto ?? '',
                            style: const TextStyle(
                              fontFamily: 'Poppins', fontSize: 11,
                              color: AppColors.textSecondary)),
                        ]),
                        const SizedBox(height: 10),
                        Row(children: [
                          _EstadoBtn(
                            label   : 'ESTABLE',
                            color   : AppColors.success,
                            icon    : Icons.check_circle,
                            selected: _estadoPaciente == 'estable',
                            onTap   : () => setState(
                              () => _estadoPaciente = 'estable')),
                          const SizedBox(width: 8),
                          _EstadoBtn(
                            label   : 'CRITICO',
                            color   : AppColors.warning,
                            icon    : Icons.warning,
                            selected: _estadoPaciente == 'critico',
                            onTap   : () => setState(
                              () => _estadoPaciente = 'critico')),
                          const SizedBox(width: 8),
                          _EstadoBtn(
                            label   : 'FALLECIDO',
                            color   : AppColors.error,
                            icon    : Icons.cancel,
                            selected: _estadoPaciente == 'fallecido',
                            onTap   : () => setState(
                              () => _estadoPaciente = 'fallecido')),
                        ]),
                      ],
                    ),
                  ),

                  // ── Notas (visible solo expandido) ────────────────────
                  if (_sheetExpanded) ...[
                    const Divider(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _notasCtrl,
                        maxLines  : 3,
                        style     : const TextStyle(fontFamily: 'Poppins',
                          fontSize: 13),
                        decoration: InputDecoration(
                          hintText   : 'Notas del servicio (opcional)',
                          hintStyle  : const TextStyle(
                            fontFamily: 'Poppins', fontSize: 12,
                            color: AppColors.textHint),
                          border     : OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                          filled     : true,
                          fillColor  : AppColors.background,
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // ── Botón finalizar ───────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity, height: 48,
                      child: ElevatedButton(
                        onPressed: prov.loading ? null : _finalizar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                        child: prov.loading
                            ? const SizedBox(width: 22, height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                            : const Text('FINALIZAR SERVICIO',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15, letterSpacing: 1)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Marcadores ────────────────────────────────────────────────────────────────

class _ParamedicPin extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: AppColors.secondary, shape: BoxShape.circle),
    child: const Icon(Icons.airport_shuttle, color: Colors.white, size: 28),
  );
}

class _PatientPin extends StatelessWidget {
  final String tipoNombre;
  const _PatientPin({required this.tipoNombre});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color       : AppColors.primary,
          borderRadius: BorderRadius.circular(8)),
        child: Text(
          tipoNombre.length > 12
              ? '${tipoNombre.substring(0, 12)}…' : tipoNombre,
          style: const TextStyle(
            fontFamily: 'Poppins', color: Colors.white,
            fontSize: 9, fontWeight: FontWeight.w700)),
      ),
      CustomPaint(
        size: const Size(10, 6),
        painter: _TrianglePainter(color: AppColors.primary),
      ),
      Container(
        width: 14, height: 14,
        decoration: const BoxDecoration(
          color: AppColors.primary, shape: BoxShape.circle),
        child: const Icon(Icons.person, color: Colors.white, size: 10),
      ),
    ],
  );
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  const _TrianglePainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }
  @override bool shouldRepaint(_TrianglePainter o) => o.color != color;
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _RouteMetric extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final Color    color;
  const _RouteMetric({
    required this.icon, required this.label,
    required this.value, required this.color,
  });
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(height: 2),
      Text(value,
        style: TextStyle(
          fontFamily: 'Poppins', fontWeight: FontWeight.w700,
          fontSize: 13, color: color)),
      Text(label,
        style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 9,
          color: AppColors.textSecondary)),
    ],
  );
}

class _EstadoBtn extends StatelessWidget {
  final String       label;
  final Color        color;
  final IconData     icon;
  final bool         selected;
  final VoidCallback onTap;
  const _EstadoBtn({
    required this.label, required this.color, required this.icon,
    required this.selected, required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color : selected ? color.withValues(alpha: 0.12) : Colors.white,
          border: Border.all(
            color: selected ? color : AppColors.divider,
            width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(10)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w700,
              fontSize: 10, color: color)),
        ]),
      ),
    ),
  );
}
