import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../core/providers/solicitud_provider.dart'; // Ruta corregida a lib/core/providers

class MapaSeguimiento extends StatelessWidget {
  const MapaSeguimiento({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SolicitudProvider>(
      builder: (context, provider, child) {
        final ubicacionActual = provider.ubicacionActual;
        final ubicacionAmbulancia = provider.ubicacionAmbulancia;

        if (ubicacionActual == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final centerPoint = ubicacionAmbulancia ?? ubicacionActual;

        return FlutterMap(
          options: MapOptions(
            initialCenter: centerPoint,
            initialZoom: 16.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.sos_go.app',
            ),
            MarkerLayer(
              markers: [
                // Marcador del Usuario
                Marker(
                  point: ubicacionActual,
                  width: 50,
                  height: 50,
                  child: const Icon(
                    Icons.person_pin_circle,
                    color: Colors.blue,
                    size: 50,
                  ),
                ),
                // Marcador de la Ambulancia
                if (ubicacionAmbulancia != null)
                  Marker(
                    point: ubicacionAmbulancia,
                    width: 50,
                    height: 50,
                    child: const Icon(
                      Icons.emergency,
                      color: Colors.red,
                      size: 50,
                    ),
                  ),
              ],
            ),
            if (ubicacionAmbulancia != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [ubicacionActual, ubicacionAmbulancia],
                    color: Colors.red.withOpacity(0.5),
                    strokeWidth: 4.0,
                    isDotted: true,
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}