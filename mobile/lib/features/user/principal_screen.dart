import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/tipo_emergencia.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/solicitud_provider.dart';
import 'guia_pa_screen.dart';
import 'sos_confirmacion_screen.dart';
import 'tracking_screen.dart';

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen>
    with SingleTickerProviderStateMixin {
  final _mapCtrl  = MapController();
  late AnimationController _pulse;
  late Animation<double>   _pulseAnim;
  bool _paraOtro = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.12)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<SolicitudProvider>();
      prov.cargarTiposEmergencia();
      prov.obtenerUbicacion();
      prov.cargarAmbulanciaDisponibles();
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _mapCtrl.dispose();
    super.dispose();
  }

  // ── Toggle "Auxiliar a otra persona" ──────────────────────────────────────
  void _onToggleAuxiliar(bool value) {
    setState(() => _paraOtro = value);
    if (value) {
      showModalBottomSheet(
        context           : context,
        isScrollControlled: true,
        backgroundColor   : Colors.transparent,
        builder           : (_) => const _GuiaAuxiliarSheet(),
      );
    }
  }

  // ── Presionar SOS ─────────────────────────────────────────────────────────
  void _onSOSPressed() {
    final prov = context.read<SolicitudProvider>();

    if (prov.solicitudActiva != null) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const TrackingScreen()));
      return;
    }

    if (prov.estado == SolicitudEstado.cargando) return; // evita doble envío

    if (prov.ubicacionActual == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          'Obteniendo ubicación GPS… espera unos segundos e intenta de nuevo.',
          style: TextStyle(fontFamily: 'Poppins')),
        duration: Duration(seconds: 3)));
      return;
    }

    if (prov.tipos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Cargando tipos de emergencia…',
          style: TextStyle(fontFamily: 'Poppins'))));
      return;
    }

    showModalBottomSheet(
      context           : context,
      isScrollControlled: true,
      backgroundColor   : Colors.transparent,
      builder           : (_) => _SOSSheet(
        tipos     : prov.tipos,
        esParaOtro: _paraOtro,
        onEnviado : () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const TrackingScreen())),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov      = context.watch<SolicitudProvider>();
    final ubicacion = prov.ubicacionActual;

    return Column(
      children: [
        // ── MAPA ──────────────────────────────────────────────────────────
        Expanded(
          flex: 2,
          child: Stack(children: [
            FlutterMap(
              mapController: _mapCtrl,
              options: MapOptions(
                initialCenter: ubicacion ?? const LatLng(2.9273, -75.2819),
                initialZoom : 14,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://a.basemaps.cartocdn.com/'
                      'rastertiles/voyager/{z}/{x}/{y}@2x.png',
                  userAgentPackageName: 'com.sosgo.app',
                  maxNativeZoom: 18,
                ),

                // Marcador usuario
                if (ubicacion != null)
                  MarkerLayer(markers: [
                    Marker(
                      point: ubicacion,
                      width: 44, height: 44,
                      child: _UserMarker()),
                  ]),

                // Ambulancias disponibles en el mapa
                MarkerLayer(
                  markers: prov.ambulancias
                      .where((a) => a['lat'] != null && a['lng'] != null)
                      .map((a) => Marker(
                        point: LatLng(
                          (a['lat'] as num).toDouble(),
                          (a['lng'] as num).toDouble()),
                        width: 44, height: 44,
                        child: _AmbulanciaMarker(
                          placa: a['placa'] as String? ?? '')))
                      .toList(),
                ),

                // Ambulancia asignada activa
                if (prov.ubicacionAmbulancia != null)
                  MarkerLayer(markers: [
                    Marker(
                      point: prov.ubicacionAmbulancia!,
                      width: 44, height: 44,
                      child: const Icon(Icons.airport_shuttle,
                        color: AppColors.success, size: 30)),
                  ]),
              ],
            ),

            // Badge ambulancias
            if (prov.ambulancias.isNotEmpty)
              Positioned(
                top: 8, left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color      : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow  : [
                      BoxShadow(
                        color    : Colors.black.withValues(alpha: 0.12),
                        blurRadius: 4)
                    ],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.airport_shuttle,
                      color: AppColors.primary, size: 14),
                    const SizedBox(width: 4),
                    Text('${prov.ambulancias.length} disponibles',
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 11,
                        fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),

            // GPS status badge
            Positioned(
              top: 8, right: 8,
              child: GestureDetector(
                onTap: () => prov.obtenerUbicacion(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color       : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow   : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 4)
                    ],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ubicacion != null
                            ? AppColors.success : Colors.orange)),
                    const SizedBox(width: 5),
                    Text(
                      ubicacion != null ? 'GPS activo' : 'Buscando GPS…',
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 10,
                        fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),

            // FAB centrar GPS
            Positioned(
              bottom: 12, right: 12,
              child: FloatingActionButton.small(
                heroTag       : 'gps_fab',
                backgroundColor: Colors.white,
                onPressed     : () {
                  if (ubicacion != null) _mapCtrl.move(ubicacion, 15);
                },
                child: const Icon(Icons.my_location,
                  color: AppColors.primary)),
            ),
          ]),
        ),

        // ── CONTROLES ─────────────────────────────────────────────────────
        Expanded(
          flex: 3,
          child: Container(
            color: AppColors.background,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Botón SOS
                FadeIn(child: GestureDetector(
                  onTap: _onSOSPressed,
                  child: AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (_, __) => Transform.scale(
                      scale: _pulseAnim.value,
                      child: Container(
                        width: 160, height: 160,
                        decoration: BoxDecoration(
                          shape    : BoxShape.circle,
                          color    : prov.estado == SolicitudEstado.cargando
                              ? Colors.grey : AppColors.primary,
                          boxShadow: [
                            BoxShadow(
                              color     : AppColors.primary.withValues(alpha: 0.45),
                              blurRadius: 40, spreadRadius: 12),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              prov.solicitudActiva != null
                                  ? Icons.local_hospital
                                  : Icons.warning_amber_rounded,
                              color: Colors.white, size: 44),
                            const Text('SOS',
                              style: TextStyle(
                                fontFamily: 'Poppins', color: Colors.white,
                                fontWeight: FontWeight.w900, fontSize: 22,
                                letterSpacing: 4)),
                            Text(
                              prov.estado == SolicitudEstado.cargando
                                  ? 'Enviando…'
                                  : prov.solicitudActiva != null
                                      ? 'Ver estado'
                                      : 'Emergencia\nPide tu ambulancia',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Poppins', color: Colors.white70,
                                fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
                const SizedBox(height: 20),

                // Toggle "Auxiliar a otra persona"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: GestureDetector(
                    onTap: () => _onToggleAuxiliar(!_paraOtro),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _paraOtro
                            ? AppColors.primary.withValues(alpha: 0.08)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _paraOtro
                              ? AppColors.primary : AppColors.divider),
                      ),
                      child: Row(children: [
                        Icon(Icons.people_alt_outlined,
                          color: _paraOtro
                              ? AppColors.primary : AppColors.textSecondary,
                          size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Auxiliar a otra persona',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700, fontSize: 14,
                                color: _paraOtro
                                    ? AppColors.primary
                                    : AppColors.textPrimary)),
                            if (_paraOtro)
                              const Text('Ver guía de primeros auxilios →',
                                style: TextStyle(
                                  fontFamily: 'Poppins', fontSize: 11,
                                  color: AppColors.primary)),
                          ],
                        )),
                        Switch(
                          value           : _paraOtro,
                          activeThumbColor: AppColors.primary,
                          activeTrackColor: AppColors.primary
                              .withValues(alpha: 0.3),
                          onChanged       : _onToggleAuxiliar),
                      ]),
                    ),
                  ),
                ),

                // Error banner con mensajes amigables
                if (prov.error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: _ErrorBanner(
                      message: prov.error!,
                      onClose: prov.clearError),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Sheet "Auxiliar a otra persona" con guía de primeros auxilios + videos ────

class _GuiaAuxiliarSheet extends StatelessWidget {
  const _GuiaAuxiliarSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize    : 0.4,
      maxChildSize    : 0.95,
      builder: (ctx, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color       : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2))),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(children: [
              Icon(Icons.health_and_safety,
                color: AppColors.primary, size: 26),
              SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Guía de Primeros Auxilios',
                    style: TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                      fontSize: 16)),
                  Text('Selecciona el tipo de emergencia para ver el video',
                    style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 11,
                      color: AppColors.textSecondary)),
                ],
              )),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GuiaPaScreen(scrollController: scrollCtrl),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── SOS Sheet ─────────────────────────────────────────────────────────────────

class _SOSSheet extends StatefulWidget {
  final List<TipoEmergencia> tipos;
  final bool                 esParaOtro;
  final VoidCallback         onEnviado;
  const _SOSSheet({
    required this.tipos,
    required this.esParaOtro,
    required this.onEnviado,
  });

  @override
  State<_SOSSheet> createState() => _SOSSheetState();
}

class _SOSSheetState extends State<_SOSSheet> {
  TipoEmergencia? _sel;
  final _notasCtrl = TextEditingController();

  @override
  void dispose() { _notasCtrl.dispose(); super.dispose(); }

  Future<void> _enviar() async {
    if (_sel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona el tipo de emergencia')));
      return;
    }
    final auth = context.read<AuthProvider>();
    final prov = context.read<SolicitudProvider>();
    Navigator.pop(context);
    final ok = await prov.enviarSOS(
      usuarioId       : auth.usuario!.id,
      tipoEmergenciaId: _sel!.id,
      notas           : _notasCtrl.text.isEmpty ? null : _notasCtrl.text,
      esParaOtro      : widget.esParaOtro,
    );
    if (!mounted) return;
    if (ok && prov.solicitudActiva != null) {
      // Navega a la pantalla de confirmación (luego al tracking)
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) =>
          SosConfirmacionScreen(solicitud: prov.solicitudActiva!)));
    } else if (prov.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.error!),
          backgroundColor: AppColors.error));
      prov.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20,
        20 + MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color       : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4,
          decoration: BoxDecoration(
            color: AppColors.divider,
            borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        const Text('¿Qué tipo de emergencia?',
          style: TextStyle(
            fontFamily: 'Poppins', fontSize: 17,
            fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          widget.esParaOtro
              ? 'Solicitando para otra persona'
              : 'La ambulancia más cercana será despachada',
          style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 12,
            color: AppColors.textSecondary)),
        const SizedBox(height: 16),

        ...widget.tipos.map((t) => GestureDetector(
          onTap: () => setState(() => _sel = t),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin  : const EdgeInsets.only(bottom: 8),
            padding : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _sel?.id == t.id
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : AppColors.background,
              border: Border.all(
                color: _sel?.id == t.id ? AppColors.primary : AppColors.divider,
                width: _sel?.id == t.id ? 2 : 1),
              borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: t.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8)),
                child: Icon(t.iconData, color: t.color, size: 20)),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.nombre,
                    style: TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: _sel?.id == t.id
                          ? AppColors.primary : AppColors.textPrimary)),
                  if (t.descripcion != null)
                    Text(t.descripcion!,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 11,
                        color: AppColors.textSecondary)),
                ],
              )),
              if (_sel?.id == t.id)
                const Icon(Icons.check_circle, color: AppColors.primary),
            ]),
          ),
        )),

        const SizedBox(height: 8),
        TextField(
          controller: _notasCtrl,
          maxLines  : 2,
          style     : const TextStyle(fontFamily: 'Poppins', fontSize: 13),
          decoration: InputDecoration(
            hintText : 'Notas adicionales (opcional)',
            hintStyle: const TextStyle(
              fontFamily: 'Poppins', color: AppColors.textHint, fontSize: 12),
            border   : OutlineInputBorder(
              borderRadius: BorderRadius.circular(12)),
            filled   : true,
            fillColor: AppColors.background,
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity, height: 52,
          child: ElevatedButton.icon(
            onPressed: _enviar,
            icon : const Icon(Icons.emergency, size: 22),
            label: const Text('ENVIAR SOS',
              style: TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                fontSize: 17, letterSpacing: 2)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14))),
          ),
        ),
      ]),
    );
  }
}

// ── Error banner con mensajes amigables ───────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String       message;
  final VoidCallback onClose;
  const _ErrorBanner({required this.message, required this.onClose});

  String get _friendly {
    if (message.toLowerCase().contains('connection refused') ||
        message.toLowerCase().contains('connection error')) {
      return 'Sin conexión al servidor. ¿Está activo el backend?\n'
          'Ejecuta: php artisan serve --port=8000';
    }
    if (message.toLowerCase().contains('gps') ||
        message.toLowerCase().contains('ubicación')) {
      return 'GPS no disponible. Activa la ubicación e intenta de nuevo.';
    }
    return message;
  }

  @override
  Widget build(BuildContext context) => Container(
    padding   : const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color : AppColors.error.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: AppColors.error.withValues(alpha: 0.3))),
    child: Row(children: [
      const Icon(Icons.warning_amber, color: AppColors.error, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(_friendly,
        style: const TextStyle(
          fontFamily: 'Poppins', color: AppColors.error, fontSize: 11))),
      GestureDetector(
        onTap: onClose,
        child: const Icon(Icons.close, color: AppColors.error, size: 16)),
    ]),
  );
}

// ── Marcadores del mapa ───────────────────────────────────────────────────────

class _UserMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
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
    ],
  );
}

class _AmbulanciaMarker extends StatelessWidget {
  final String placa;
  const _AmbulanciaMarker({required this.placa});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.airport_shuttle, color: Colors.white, size: 12),
          if (placa.isNotEmpty) ...[
            const SizedBox(width: 3),
            Text(placa, style: const TextStyle(
              fontFamily: 'Poppins', color: Colors.white,
              fontSize: 8, fontWeight: FontWeight.w700)),
          ],
        ]),
      ),
    ],
  );
}
