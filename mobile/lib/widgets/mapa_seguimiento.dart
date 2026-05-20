import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart'; // Mantenerlo, es vital para LatLng
import 'package:provider/provider.dart';
import '../core/providers/solicitud_provider.dart';

class MapaSeguimiento extends StatelessWidget {
  const MapaSeguimiento({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SolicitudProvider>(
      builder: (context, provider, child) {
        final LatLng? ubicacionActual = provider.ubicacionActual;
        final LatLng? ubicacionAmbulancia = provider.ubicacionAmbulancia;

        // Si no hay ubicación del usuario, mostramos carga
        if (ubicacionActual == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 10),
                Text("Obteniendo tu ubicación..."),
              ],
            ),
          );
        }

        // El mapa se centra en la ambulancia si existe, si no, en el usuario
        final centerPoint = ubicacionAmbulancia ?? ubicacionActual;

        return FlutterMap(
          options: MapOptions(
            initialCenter: centerPoint,
            initialZoom: 16.0,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate, // Evita rotar el mapa por accidente
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.sos_go.app',
            ),
            // Capa de Línea (Ruta)
            if (ubicacionAmbulancia != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [ubicacionActual, ubicacionAmbulancia],
                    color: Colors.red.withOpacity(0.5),
                    strokeWidth: 4.0,
                    pattern: const StrokePattern.dotted(), // Corrección aplicada
                  ),
                ],
              ),
            // Capa de Marcadores
            MarkerLayer(
              markers: [
                // Marcador del Usuario (Punto Azul)
                Marker(
                  point: ubicacionActual,
                  width: 50,
                  height: 50,
                  child: const Icon(
                    Icons.person_pin_circle,
                    color: Colors.blue,
                    size: 45,
                  ),
                ),
                // Marcador de la Ambulancia (Icono Médico)
                if (ubicacionAmbulancia != null)
                  Marker(
                    point: ubicacionAmbulancia,
                    width: 50,
                    height: 50,
                    child: const Icon(
                      Icons.local_hospital, // Icono más descriptivo para ambulancia
                      color: Colors.red,
                      size: 45,
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}