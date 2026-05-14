import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/tipo_emergencia.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/solicitud_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../widgets/estado_solicitud_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _mapController = MapController();
  late AnimationController _pulseController;
  late Animation<double>   _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Cargar ubicacion y tipos de emergencia
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SolicitudProvider>()
        ..cargarTiposEmergencia()
        ..obtenerUbicacion();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _mostrarDialogoSOS() {
    final prov = context.read<SolicitudProvider>();
    if (prov.tipos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cargando tipos de emergencia...')),
      );
      return;
    }

    showModalBottomSheet(
      context      : context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder      : (_) => _SeleccionEmergenciaSheet(tipos: prov.tipos),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final prov    = context.watch<SolicitudProvider>();
    final ubicacion = prov.ubicacionActual;
    final hayActiva = prov.solicitudActiva != null;

    return Scaffold(
      body: Stack(
        children: [
          // ── MAPA ──────────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: ubicacion ?? const LatLng(4.6097, -74.0817),
              initialZoom : 15,
            ),
            children: [
              // Tiles OpenStreetMap (sin API key)
              TileLayer(
                urlTemplate: 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                userAgentPackageName: 'com.sosgo.app',
              ),

              // Marcador usuario
              if (ubicacion != null)
                MarkerLayer(markers: [
                  Marker(
                    point : ubicacion,
                    width : 60, height: 60,
                    child : _buildUserMarker(),
                  ),
                ]),

              // Marcador ambulancia (cuando está asignada)
              if (prov.ubicacionAmbulancia != null)
                MarkerLayer(markers: [
                  Marker(
                    point : prov.ubicacionAmbulancia!,
                    width : 50, height: 50,
                    child : _buildAmbulanciaMarker(),
                  ),
                ]),

              // Linea entre usuario y ambulancia
              if (ubicacion != null && prov.ubicacionAmbulancia != null)
                PolylineLayer(polylines: [
                  Polyline(
                    points      : [ubicacion, prov.ubicacionAmbulancia!],
                    color       : AppColors.secondary.withOpacity(0.7),
                    strokeWidth : 3,
                    isDotted    : true,
                  ),
                ]),
            ],
          ),

          // ── HEADER ────────────────────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: FadeInDown(child: _buildHeader(auth)),
          ),

          // ── CARD SOLICITUD ACTIVA ─────────────────────────────────────────
          if (hayActiva)
            Positioned(
              bottom: 140, left: 16, right: 16,
              child: FadeInUp(child:
                EstadoSolicitudCard(solicitud: prov.solicitudActiva!,
                  onCancelar: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title  : const Text('Cancelar solicitud'),
                        content: const Text('¿Estás seguro que deseas cancelar la ambulancia?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false),
                            child: const Text('No')),
                          TextButton(onPressed: () => Navigator.pop(context, true),
                            child: const Text('Sí, cancelar',
                              style: TextStyle(color: AppColors.error))),
                        ],
                      ),
                    );
                    if (ok == true && mounted) {
                      await context.read<SolicitudProvider>().cancelarSolicitud();
                    }
                  },
                ),
              ),
            ),

          // ── BOTÓN SOS ─────────────────────────────────────────────────────
          Positioned(
            bottom: 32, left: 0, right: 0,
            child: Center(
              child: FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: hayActiva
                  ? _buildBtnCentrar(ubicacion)
                  : _buildBtnSOS(),
              ),
            ),
          ),

          // ── BOTÓN CENTRAR GPS ─────────────────────────────────────────────
          Positioned(
            bottom: 120, right: 16,
            child: FloatingActionButton.small(
              heroTag       : 'gps',
              backgroundColor: AppColors.surface,
              onPressed     : () {
                if (ubicacion != null) {
                  _mapController.move(ubicacion, 15);
                }
              },
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),

          // ── ERROR OVERLAY ─────────────────────────────────────────────────
          if (prov.error != null)
            Positioned(
              top: 120, left: 16, right: 16,
              child: _buildErrorBanner(prov),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 52, 16, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Row(children: [
        const Icon(Icons.emergency, color: Colors.white, size: 28),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('SOS Go', style: TextStyle(fontFamily: 'Poppins', 
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            Text('Hola, ${auth.usuario?.nombre ?? ''}',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white70, fontSize: 13)),
          ]),
        ),
        IconButton(
          icon    : const Icon(Icons.logout, color: Colors.white),
          tooltip : 'Cerrar sesión',
          onPressed: () async {
            await context.read<AuthProvider>().logout();
            if (mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            }
          },
        ),
      ]),
    );
  }

  Widget _buildBtnSOS() {
    return GestureDetector(
      onTap: _mostrarDialogoSOS,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (_, __) => Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 130, height: 130,
            decoration: BoxDecoration(
              shape     : BoxShape.circle,
              color     : AppColors.primary,
              boxShadow : [
                BoxShadow(color: AppColors.primary.withOpacity(0.5),
                  blurRadius: 30, spreadRadius: 10),
              ],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.emergency, color: Colors.white, size: 48),
              Text('SOS', style: TextStyle(fontFamily: 'Poppins', 
                color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20,
                letterSpacing: 4)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildBtnCentrar(LatLng? ubicacion) {
    return ElevatedButton.icon(
      onPressed: () {
        if (ubicacion != null) _mapController.move(ubicacion, 15);
      },
      icon : const Icon(Icons.my_location),
      label: Text('Ver mi ubicación', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape  : RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }

  Widget _buildUserMarker() => Stack(alignment: Alignment.center, children: [
    Container(
      width: 60, height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withOpacity(0.15),
      ),
    ),
    Container(
      width: 22, height: 22,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 14),
    ),
  ]);

  Widget _buildAmbulanciaMarker() => Container(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.secondary,
    ),
    child: const Icon(Icons.local_hospital, color: Colors.white, size: 30),
  );

  Widget _buildErrorBanner(SolicitudProvider prov) => Material(
    elevation   : 4,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding    : const EdgeInsets.all(14),
      decoration : BoxDecoration(
        color        : AppColors.error,
        borderRadius : BorderRadius.circular(12),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(prov.error!,
          style: TextStyle(fontFamily: 'Poppins', color: Colors.white, fontSize: 13))),
        IconButton(
          icon     : const Icon(Icons.close, color: Colors.white, size: 18),
          onPressed: prov.clearError,
          padding  : EdgeInsets.zero,
        ),
      ]),
    ),
  );
}

// ── Bottom sheet selección tipo emergencia ────────────────────────────────
class _SeleccionEmergenciaSheet extends StatefulWidget {
  final List<TipoEmergencia> tipos;
  const _SeleccionEmergenciaSheet({required this.tipos});

  @override
  State<_SeleccionEmergenciaSheet> createState() => _SeleccionEmergenciaSheetState();
}

class _SeleccionEmergenciaSheetState extends State<_SeleccionEmergenciaSheet> {
  TipoEmergencia? _seleccionado;
  final _notasCtrl = TextEditingController();

  @override
  void dispose() { _notasCtrl.dispose(); super.dispose(); }

  Future<void> _enviar() async {
    if (_seleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona el tipo de emergencia')));
      return;
    }

    final auth = context.read<AuthProvider>();
    final prov = context.read<SolicitudProvider>();
    Navigator.pop(context);

    final ok = await prov.enviarSOS(
      usuarioId       : auth.usuario!.id,
      tipoEmergenciaId: _seleccionado!.id,
      notas           : _notasCtrl.text.isEmpty ? null : _notasCtrl.text,
    );

    if (!mounted) return;
    if (!ok && prov.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.error!), backgroundColor: AppColors.error));
      prov.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20,
        20 + MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color        : AppColors.surface,
        borderRadius : BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Handle
        Container(width: 40, height: 4,
          decoration: BoxDecoration(color: AppColors.divider,
            borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),

        Text('¿Qué tipo de emergencia?',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700,
            color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text('Selecciona para enviar la ambulancia más cercana',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary),
          textAlign: TextAlign.center),
        const SizedBox(height: 20),

        // Lista de tipos
        ...widget.tipos.map((tipo) => _TipoEmergenciaTile(
          tipo      : tipo,
          seleccionado: _seleccionado?.id == tipo.id,
          onTap     : () => setState(() => _seleccionado = tipo),
        )),

        const SizedBox(height: 16),

        // Notas adicionales
        TextField(
          controller: _notasCtrl,
          maxLines  : 2,
          decoration: InputDecoration(
            hintText    : 'Notas adicionales (opcional)',
            hintStyle   : TextStyle(fontFamily: 'Poppins', color: AppColors.textHint, fontSize: 13),
            border      : OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled      : true, fillColor: AppColors.background,
          ),
        ),
        const SizedBox(height: 20),

        // Botón enviar SOS
        SizedBox(
          width: double.infinity, height: 54,
          child: ElevatedButton.icon(
            onPressed: _enviar,
            icon : const Icon(Icons.emergency, size: 24),
            label: Text('ENVIAR SOS',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w800, fontSize: 18,
                letterSpacing: 2)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 4,
            ),
          ),
        ),
      ]),
    );
  }
}

class _TipoEmergenciaTile extends StatelessWidget {
  final TipoEmergencia tipo;
  final bool           seleccionado;
  final VoidCallback   onTap;

  const _TipoEmergenciaTile({required this.tipo, required this.seleccionado, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin  : const EdgeInsets.only(bottom: 8),
        padding : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color : seleccionado ? AppColors.primary.withOpacity(0.1) : AppColors.background,
          border: Border.all(
            color: seleccionado ? AppColors.primary : AppColors.divider,
            width: seleccionado ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Text(tipo.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tipo.nombre,
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                color: seleccionado ? AppColors.primary : AppColors.textPrimary)),
            if (tipo.descripcion != null)
              Text(tipo.descripcion!,
                style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          if (seleccionado)
            const Icon(Icons.check_circle, color: AppColors.primary),
        ]),
      ),
    );
  }
}
