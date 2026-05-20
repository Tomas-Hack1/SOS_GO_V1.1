import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/paramedico_solicitud_provider.dart';

class MapaRespuestaScreen extends StatefulWidget {
  const MapaRespuestaScreen({super.key});

  @override
  State<MapaRespuestaScreen> createState() => _MapaRespuestaScreenState();
}

class _MapaRespuestaScreenState extends State<MapaRespuestaScreen> {
  final _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ParamedicoSolicitudProvider>();
    final solicitud = prov.activa;
    final miUbicacion = prov.ubicacionActual;

    if (solicitud == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de Emergencia')),
        body: const Center(child: Text('No hay ninguna solicitud activa.')),
      );
    }

    final ubicacionUsuario = LatLng(solicitud.lat, solicitud.lng);
    final centroInicial = miUbicacion ?? ubicacionUsuario;

    return Scaffold(
      appBar: AppBar(
        title: Text('Emergencia SOS #${solicitud.id}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: centroInicial,
              initialZoom: 15,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sosgo.app',
              ),
              MarkerLayer(
                markers: [
                  // Marcador del Paciente (Usuario)
                  Marker(
                    point: ubicacionUsuario,
                    width: 60,
                    height: 60,
                    child: const Icon(Icons.person_pin_circle, color: AppColors.error, size: 50),
                  ),
                  // Marcador de la Ambulancia (Paramédico)
                  if (miUbicacion != null)
                    Marker(
                      point: miUbicacion,
                      width: 50,
                      height: 50,
                      child: Container(
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.secondary),
                        child: const Icon(Icons.local_hospital, color: Colors.white, size: 30),
                      ),
                    ),
                ],
              ),
              if (miUbicacion != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [miUbicacion, ubicacionUsuario],
                      color: AppColors.primary.withOpacity(0.6),
                      strokeWidth: 4,
                      pattern: const StrokePattern.dotted(),
                    ),
                  ],
                ),
            ],
          ),

          // Botón de centrado
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton.small(
              heroTag: 'center_paramedico',
              backgroundColor: AppColors.surface,
              onPressed: () {
                if (miUbicacion != null) _mapController.move(miUbicacion, 16);
              },
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),

          // Panel de Control Inferior
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _PanelControlParamedico(
              solicitudId: solicitud.id,
              estadoActual: solicitud.estadoActual,
              notas: solicitud.notas,
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelControlParamedico extends StatefulWidget {
  final int     solicitudId;
  final String  estadoActual;
  final String? notas;

  const _PanelControlParamedico({
    required this.solicitudId,
    required this.estadoActual,
    this.notas,
  });

  @override
  State<_PanelControlParamedico> createState() => _PanelControlParamedicoState();
}

class _PanelControlParamedicoState extends State<_PanelControlParamedico> {
  bool _loading = false;

  Future<void> _cambiarEstado(String nuevoEstado, {bool cerrar = false}) async {
    setState(() => _loading = true);
    final prov = context.read<ParamedicoSolicitudProvider>();
    final ok   = await prov.actualizarEstado(widget.solicitudId, nuevoEstado);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok && cerrar) Navigator.pop(context);
    if (!ok && prov.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.error!), backgroundColor: AppColors.error));
      prov.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Indicador de etapa
            _buildEtapaBanner(),
            const SizedBox(height: 12),

            if (widget.notas != null && widget.notas!.isNotEmpty) ...[
              const Text('Notas del paciente:',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 4),
              Text(widget.notas!,
                style: const TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary, fontSize: 13)),
              const Divider(height: 20),
            ],

            _buildBotones(),
          ],
        ),
      ),
    );
  }

  Widget _buildEtapaBanner() {
    final info = _etapaInfo[widget.estadoActual];
    if (info == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color       : (info['color'] as Color).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border      : Border.all(color: (info['color'] as Color).withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Icon(info['icono'] as IconData, color: info['color'] as Color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(info['label'] as String,
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
              color: info['color'] as Color, fontSize: 14)),
        ),
      ]),
    );
  }

  Widget _buildBotones() {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    switch (widget.estadoActual) {
      case 'pendiente':
        return _botonPrimario(
          label  : 'ACEPTAR EMERGENCIA',
          icono  : Icons.check_circle_outline,
          color  : AppColors.primary,
          onTap  : () => _cambiarEstado('asignada'),
        );

      case 'asignada':
        return _botonPrimario(
          label  : 'SALIR EN CAMINO',
          icono  : Icons.airport_shuttle,
          color  : AppColors.secondary,
          onTap  : () => _cambiarEstado('en_camino'),
        );

      case 'en_camino':
        return _botonPrimario(
          label  : 'LLEGUÉ A LA ESCENA',
          icono  : Icons.location_on,
          color  : AppColors.warning,
          onTap  : () => _cambiarEstado('en_escena'),
        );

      case 'en_escena':
        return Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _cambiarEstado('finalizada', cerrar: true),
              icon : const Icon(Icons.check_circle, size: 18),
              label: const Text('FINALIZAR',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _cambiarEstado('cancelada', cerrar: true),
              icon : const Icon(Icons.cancel_outlined, size: 18),
              label: const Text('CANCELAR',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
            ),
          ),
        ]);

      default:
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Solicitud ${widget.estadoActual}',
              style: const TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          ),
        );
    }
  }

  Widget _botonPrimario({
    required String   label,
    required IconData icono,
    required Color    color,
    required VoidCallback onTap,
  }) => SizedBox(
    width: double.infinity, height: 52,
    child: ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 2,
      ),
      onPressed: onTap,
      icon : Icon(icono, size: 20),
      label: Text(label,
        style: const TextStyle(fontFamily: 'Poppins',
          fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.5)),
    ),
  );

  static const _etapaInfo = {
    'pendiente' : {'label': 'Nueva emergencia — pendiente de aceptar', 'icono': Icons.hourglass_empty,    'color': AppColors.textSecondary},
    'asignada'  : {'label': 'Asignada — listo para salir',              'icono': Icons.check_circle,       'color': AppColors.primary},
    'en_camino' : {'label': 'En camino hacia el paciente',              'icono': Icons.airport_shuttle,    'color': AppColors.secondary},
    'en_escena' : {'label': 'En escena — atendiendo al paciente',       'icono': Icons.medical_services,   'color': AppColors.warning},
    'finalizada': {'label': 'Atención finalizada',                      'icono': Icons.check_circle,       'color': AppColors.success},
    'cancelada' : {'label': 'Solicitud cancelada',                      'icono': Icons.cancel,             'color': AppColors.error},
  };
}