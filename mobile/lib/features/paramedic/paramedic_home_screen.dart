import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/solicitud.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/paramedic_provider.dart';
import '../../core/services/paramedic_service.dart';
import 'active_service_screen.dart';
import 'emergency_request_screen.dart';

class ParamedicHomeScreen extends StatefulWidget {
  const ParamedicHomeScreen({super.key});

  @override
  State<ParamedicHomeScreen> createState() => _ParamedicHomeScreenState();
}

class _ParamedicHomeScreenState extends State<ParamedicHomeScreen> {
  final _mapCtrl = MapController();
  int _prevPendientesCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth  = context.read<AuthProvider>();
      final prov  = context.read<ParamedicProvider>();
      final id    = auth.usuario?.id;
      if (id != null && prov.estado == ParamedicEstado.idle) {
        prov.verificarTurnoActivo(id);
      }
    });
  }

  @override
  void dispose() {
    _mapCtrl.dispose();
    super.dispose();
  }

  // ── Detecta nuevas emergencias y muestra alerta automática ────────────────
  void _checkNuevaEmergencia(
      List<Solicitud> pendientes, BuildContext context) {
    if (pendientes.length > _prevPendientesCount && pendientes.isNotEmpty) {
      _prevPendientesCount = pendientes.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _mostrarAlertaEmergencia(context, pendientes.first);
      });
    } else {
      _prevPendientesCount = pendientes.length;
    }
  }

  // ── Diálogo de alerta de emergencia ──────────────────────────────────────
  void _mostrarAlertaEmergencia(BuildContext ctx, Solicitud sol) {
    final tipo = sol.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';
    showDialog(
      context          : ctx,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          // Header rojo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(children: [
              const Icon(Icons.emergency, color: Colors.white, size: 48),
              const SizedBox(height: 8),
              const Text('¡NUEVA EMERGENCIA!',
                style: TextStyle(
                  fontFamily: 'Poppins', color: Colors.white,
                  fontWeight: FontWeight.w900, fontSize: 18,
                  letterSpacing: 1)),
            ]),
          ),
          // Cuerpo
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  const Icon(Icons.favorite, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tipo,
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                      fontSize: 14))),
                ]),
              ),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                Column(children: [
                  const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                  const SizedBox(height: 2),
                  Text('${sol.lat.toStringAsFixed(4)},',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11)),
                  Text(sol.lng.toStringAsFixed(4),
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11)),
                ]),
                Container(width: 1, height: 40, color: AppColors.divider),
                Column(children: [
                  const Icon(Icons.access_time, color: AppColors.warning, size: 20),
                  const SizedBox(height: 2),
                  Text('${sol.tiempoEstimado ?? '--'} min',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11)),
                  const Text('Est.',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                      color: AppColors.textSecondary)),
                ]),
              ]),
            ]),
          ),
          // Botones
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: Colors.black26)),
                child: const Text('Ignorar',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              )),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(ctx,
                    MaterialPageRoute(builder: (_) =>
                      EmergencyRequestScreen(solicitud: sol)));
                },
                icon : const Icon(Icons.emergency, size: 18),
                label: const Text('VER EMERGENCIA',
                  style: TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w800, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
              )),
            ]),
          ),
        ]),
      ),
    );
  }

  // ── Iniciar turno ─────────────────────────────────────────────────────────
  Future<void> _iniciarTurno() async {
    final prov    = context.read<ParamedicProvider>();
    final auth    = context.read<AuthProvider>();
    final paramId = auth.usuario?.id;
    if (paramId == null) return;

    if (!mounted) return;
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(
        color: AppColors.primary)));

    final todas = await ParamedicService.getAllAmbulancia();
    if (!mounted) return;
    Navigator.pop(context);

    if (todas.isEmpty) {
      _snack('No hay ambulancias registradas. Contacta al administrador.',
        error: true);
      return;
    }

    final sel = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AmbulanciaDialog(ambulancias: todas));

    if (sel == null || !mounted) return;
    if ((sel['estado'] as String?) != 'disponible') {
      _snack('Esa ambulancia no está disponible.', error: true);
      return;
    }

    await prov.iniciarTurno(
      sel['id'] as int, sel['placa'] as String, paramId);

    if (mounted && prov.error != null) {
      _snack(prov.error!, error: true);
      prov.clearError();
    }
  }

  Future<void> _confirmarFinTurno() async {
    final prov = context.read<ParamedicProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title  : const Text('Finalizar turno'),
        content: const Text('¿Deseas finalizar tu turno activo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí',
              style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok == true) await prov.finalizarTurno();
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 13)),
      backgroundColor: error ? AppColors.error : AppColors.success,
      duration: const Duration(seconds: 4)));
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ParamedicProvider>();

    // Solo alerta por emergencias a ≤3 km
    _checkNuevaEmergencia(prov.pendientesCercanos, context);

    // Si hay servicio activo, mostrar mapa de ruta directamente
    if (prov.estado == ParamedicEstado.atendiendoEmergencia) {
      return const ActiveServiceScreen();
    }

    if (prov.estado == ParamedicEstado.enTurno) {
      return _buildMapView(prov);
    }

    return _buildIdleView(prov);
  }

  // ── Vista MAPA (turno activo) ─────────────────────────────────────────────
  Widget _buildMapView(ParamedicProvider prov) {
    final paramLoc = prov.ubicacionActual;
    final mapCenter = paramLoc ?? const LatLng(4.6097, -74.0817);

    return Stack(children: [
      // ── MAPA ──────────────────────────────────────────────────────────────
      FlutterMap(
        mapController: _mapCtrl,
        options: MapOptions(
          initialCenter: mapCenter,
          initialZoom : 14,
        ),
        children: [
          TileLayer(
            urlTemplate        : 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
            userAgentPackageName: 'com.sosgo.app',
          ),

          // Marcador ambulancia (GPS del paramédico)
          if (paramLoc != null)
            MarkerLayer(markers: [
              Marker(
                point: paramLoc,
                width: 50, height: 50,
                child: _AmbulanciaMarker(
                  placa: prov.ambulanciaPlaca ?? ''),
              ),
            ]),

          // Marcadores de solicitudes pendientes
          MarkerLayer(
            markers: prov.pendientes.map((s) => Marker(
              point: LatLng(s.lat, s.lng),
              width: 50, height: 60,
              child: _PacienteMarker(
                tipo: s.tipoEmergencia?['nombre'] as String? ?? '!'),
            )).toList(),
          ),
        ],
      ),

      // ── INFO SUPERIOR ──────────────────────────────────────────────────────
      Positioned(
        top: 10, left: 10,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 6)
            ],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 10, height: 10,
              decoration: BoxDecoration(
                color: paramLoc != null
                    ? AppColors.success : Colors.orange,
                shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(prov.ambulanciaPlaca ?? '---',
                style: const TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: 13)),
              Text(
                paramLoc != null ? 'GPS activo' : 'Sin GPS',
                style: const TextStyle(
                  fontFamily: 'Poppins', fontSize: 10,
                  color: AppColors.textSecondary)),
            ]),
          ]),
        ),
      ),

      // ── FABs ──────────────────────────────────────────────────────────────
      Positioned(
        right: 12, bottom: prov.hayPendientes ? 200 : 90,
        child: Column(children: [
          FloatingActionButton.small(
            heroTag: 'center_ambu',
            backgroundColor: Colors.white,
            onPressed: () {
              if (paramLoc != null) _mapCtrl.move(paramLoc, 15);
            },
            child: const Icon(Icons.my_location, color: AppColors.secondary)),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'fin_turno',
            backgroundColor: Colors.grey.shade600,
            onPressed: _confirmarFinTurno,
            child: const Icon(Icons.stop_circle, color: Colors.white)),
        ]),
      ),

      // ── TARJETA EMERGENCIAS CERCANAS (≤3 km) ──────────────────────────────
      if (prov.hayPendientesCercanos)
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: _EmergenciaCard(
            solicitud       : prov.pendientesCercanos.first,
            distanciaTexto  : prov.distanciaTexto(prov.pendientesCercanos.first),
            onVer           : () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => EmergencyRequestScreen(
                solicitud: prov.pendientesCercanos.first))),
            totalPendientes: prov.pendientesCercanos.length,
          ),
        ),

      // ── SIN SOLICITUDES ────────────────────────────────────────────────────
      if (!prov.hayPendientesCercanos)
        Positioned(
          bottom: 20, left: 20, right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 8)
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline,
                  color: AppColors.success, size: 18),
                SizedBox(width: 8),
                Text('Sin solicitudes pendientes — en espera',
                  style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
    ]);
  }

  // ── Vista IDLE (sin turno) ────────────────────────────────────────────────
  Widget _buildIdleView(ParamedicProvider prov) {
    return SingleChildScrollView(
      child: Column(children: [
        const SizedBox(height: 32),
        Container(
          width: 180, height: 180,
          decoration: const BoxDecoration(
            color: Color(0xFFF5ECE8), shape: BoxShape.circle),
          child: const Icon(Icons.airport_shuttle,
            color: Color(0xFFD32F2F), size: 96),
        ),
        const SizedBox(height: 20),
        const Text('Sin turno activo',
          style: TextStyle(
            fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 20)),
        const SizedBox(height: 6),
        const Text('Inicia turno para recibir emergencias',
          style: TextStyle(
            fontFamily: 'Poppins', fontSize: 13,
            color: AppColors.textSecondary)),
        const SizedBox(height: 28),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: SizedBox(
            width: double.infinity, height: 54,
            child: ElevatedButton(
              onPressed: prov.loading ? null : _iniciarTurno,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
                elevation: 4),
              child: prov.loading
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                  : const Text('INICIAR TURNO',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                        fontSize: 16, letterSpacing: 1)),
            ),
          ),
        ),

        if (prov.error != null) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.error_outline,
                  color: AppColors.error, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(prov.error!,
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 12,
                    color: AppColors.error))),
                GestureDetector(
                  onTap: prov.clearError,
                  child: const Icon(Icons.close,
                    color: AppColors.error, size: 16)),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 80),
      ]),
    );
  }
}

// ── Tarjeta de emergencia pendiente (bottom card) ─────────────────────────────

class _EmergenciaCard extends StatelessWidget {
  final Solicitud    solicitud;
  final VoidCallback onVer;
  final int          totalPendientes;
  final String       distanciaTexto;

  const _EmergenciaCard({
    required this.solicitud,
    required this.onVer,
    required this.totalPendientes,
    this.distanciaTexto = '--',
  });

  @override
  Widget build(BuildContext context) {
    final tipo = solicitud.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';

    return Container(
      margin    : const EdgeInsets.all(12),
      padding   : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12, offset: const Offset(0, -2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Badge
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.notifications_active,
                  color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text('$totalPendientes solicitud(es) pendiente(s)',
                  style: const TextStyle(
                    fontFamily: 'Poppins', color: Colors.white,
                    fontWeight: FontWeight.w700, fontSize: 11)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),

          // Info emergencia
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Icon(Icons.emergency, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(tipo,
                style: const TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: 14))),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(distanciaTexto,
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                    fontSize: 13, color: AppColors.primary)),
                const Text('distancia',
                  style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 9,
                    color: AppColors.textSecondary)),
              ]),
            ]),
          ),
          const SizedBox(height: 10),

          // Botón ver emergencia
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onVer,
              icon : const Icon(Icons.arrow_forward, size: 18),
              label: const Text('VER EMERGENCIA',
                style: TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                  fontSize: 14, letterSpacing: 0.5)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Marcadores del mapa ───────────────────────────────────────────────────────

class _AmbulanciaMarker extends StatelessWidget {
  final String placa;
  const _AmbulanciaMarker({required this.placa});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color       : AppColors.secondary,
          borderRadius: BorderRadius.circular(20),
          boxShadow   : [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.4),
              blurRadius: 8)
          ]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.airport_shuttle, color: Colors.white, size: 16),
          if (placa.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(placa,
              style: const TextStyle(
                fontFamily: 'Poppins', color: Colors.white,
                fontWeight: FontWeight.w700, fontSize: 10)),
          ],
        ]),
      ),
    ],
  );
}

class _PacienteMarker extends StatelessWidget {
  final String tipo;
  const _PacienteMarker({required this.tipo});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color      : AppColors.primary,
          borderRadius: BorderRadius.circular(6)),
        child: Text(
          tipo.length > 10 ? '${tipo.substring(0, 10)}…' : tipo,
          style: const TextStyle(
            fontFamily: 'Poppins', color: Colors.white,
            fontSize: 8, fontWeight: FontWeight.w700)),
      ),
      Container(
        width: 18, height: 18,
        decoration: const BoxDecoration(
          color: AppColors.primary, shape: BoxShape.circle),
        child: const Icon(Icons.person, color: Colors.white, size: 11),
      ),
    ],
  );
}

// ── Diálogo selección ambulancia ──────────────────────────────────────────────
class _AmbulanciaDialog extends StatefulWidget {
  final List<Map<String, dynamic>> ambulancias;
  const _AmbulanciaDialog({required this.ambulancias});

  @override
  State<_AmbulanciaDialog> createState() => _AmbulanciaDialogState();
}

class _AmbulanciaDialogState extends State<_AmbulanciaDialog> {
  Map<String, dynamic>? _sel;

  @override
  Widget build(BuildContext context) {
    final disponibles = widget.ambulancias
        .where((a) => a['estado'] == 'disponible').toList();
    final otras = widget.ambulancias
        .where((a) => a['estado'] != 'disponible').toList();

    return AlertDialog(
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Selecciona tu ambulancia',
          style: TextStyle(
            fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 16)),
        Text('${disponibles.length} disponibles de ${widget.ambulancias.length}',
          style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 11,
            color: AppColors.textSecondary)),
      ]),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(shrinkWrap: true, children: [
          if (disponibles.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200)),
              child: const Row(children: [
                Icon(Icons.warning_amber, color: Colors.orange),
                SizedBox(width: 8),
                Expanded(child: Text(
                  'No hay ambulancias disponibles.',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12))),
              ]),
            ),

          ...disponibles.map((a) => _AmbItem(
            a: a, selected: _sel?['id'] == a['id'],
            onTap: () => setState(() => _sel = a))),

          if (otras.isNotEmpty && disponibles.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider()),
            const Text('No disponibles',
              style: TextStyle(
                fontFamily: 'Poppins', fontSize: 11,
                color: AppColors.textSecondary)),
            const SizedBox(height: 4),
          ],
          ...otras.map((a) => Opacity(
            opacity: 0.45,
            child: _AmbItem(a: a, selected: false, onTap: null))),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: _sel == null
              ? null : () => Navigator.pop(context, _sel),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            foregroundColor: Colors.white),
          child: const Text('Confirmar',
            style: TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class _AmbItem extends StatelessWidget {
  final Map<String, dynamic> a;
  final bool       selected;
  final VoidCallback? onTap;
  const _AmbItem({required this.a, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final estado = a['estado'] as String? ?? '';
    final color  = estado == 'disponible' ? AppColors.success
        : estado == 'en_servicio' ? AppColors.warning : AppColors.textSecondary;
    final label  = estado == 'disponible' ? 'Disponible'
        : estado == 'en_servicio' ? 'En servicio' : 'Mantenimiento';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin  : const EdgeInsets.only(bottom: 8),
        padding : const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color : selected ? AppColors.success.withValues(alpha: 0.08) : Colors.grey.shade50,
          border: Border.all(
            color: selected ? AppColors.success : Colors.grey.shade300,
            width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Icon(Icons.airport_shuttle, color: color, size: 26),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a['placa'] as String? ?? '---',
                style: TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: selected ? AppColors.success : AppColors.textPrimary)),
              Text('${a['nombre'] ?? ''} • ${(a['tipo'] as Map<String, dynamic>?)?['nombre'] ?? ''}',
                style: const TextStyle(
                  fontFamily: 'Poppins', fontSize: 11,
                  color: AppColors.textSecondary)),
            ],
          )),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10)),
            child: Text(label,
              style: TextStyle(
                fontFamily: 'Poppins', fontSize: 10,
                fontWeight: FontWeight.w700, color: color))),
          if (selected) ...[
            const SizedBox(width: 4),
            const Icon(Icons.check_circle, color: AppColors.success),
          ],
        ]),
      ),
    );
  }
}
