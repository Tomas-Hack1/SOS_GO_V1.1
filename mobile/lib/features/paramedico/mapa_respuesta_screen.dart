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

class _PanelControlParamedico extends StatelessWidget {
  final int solicitudId;
  final String estadoActual;
  final String? notas;

  const _PanelControlParamedico({
    required this.solicitudId,
    required this.estadoActual,
    this.notas,
  });

  @override
  Widget build(BuildContext context) {
    final prov = context.read<ParamedicoSolicitudProvider>();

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
            if (notas != null && notas!.isNotEmpty) ...[
              const Text('Notas del usuario:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(notas!, style: const TextStyle(color: AppColors.textSecondary)),
              const Divider(height: 20),
            ],
            
            // Lógica de botones según el estado
            if (estadoActual == 'pendiente')
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                  onPressed: () => prov.actualizarEstado(solicitudId, 'en_curso'),
                  child: const Text('ACEPTAR Y PONER EN CURSO', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            else if (estadoActual == 'en_curso')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success, 
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14)
                      ),
                      onPressed: () async {
                        final ok = await prov.actualizarEstado(solicitudId, 'finalizada');
                        if (ok && context.mounted) Navigator.pop(context); // Regresa a la lista
                      },
                      child: const Text('FINALIZAR', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 14)
                      ),
                      onPressed: () async {
                        final ok = await prov.actualizarEstado(solicitudId, 'cancelada');
                        if (ok && context.mounted) Navigator.pop(context);
                      },
                      child: const Text('CANCELAR'),
                    ),
                  ),
                ],
              )
            else
              Center(
                child: Text(
                  'Solicitud $estadoActual',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}