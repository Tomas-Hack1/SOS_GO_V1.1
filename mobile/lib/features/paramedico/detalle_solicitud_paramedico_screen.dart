import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/solicitud.dart';
import '../../core/providers/paramedico_solicitud_provider.dart';

class DetalleSolicitudParamedicoScreen extends StatefulWidget {
  final Solicitud solicitud;
  const DetalleSolicitudParamedicoScreen({super.key, required this.solicitud});

  @override
  State<DetalleSolicitudParamedicoScreen> createState() =>
      _DetalleSolicitudParamedicoScreenState();
}

class _DetalleSolicitudParamedicoScreenState
    extends State<DetalleSolicitudParamedicoScreen> {
  late Solicitud _solicitud;

  static const _estadosOrden = [
    'pendiente', 'asignada', 'en_camino', 'en_escena', 'finalizada',
  ];

  @override
  void initState() {
    super.initState();
    _solicitud = widget.solicitud;
    context.read<ParamedicoSolicitudProvider>().seleccionarSolicitud(_solicitud);
  }

  Future<void> _cambiarEstado(String nuevoEstado) async {
    final ok = await context
        .read<ParamedicoSolicitudProvider>()
        .actualizarEstado(_solicitud.id, nuevoEstado);

    if (!mounted) return;
    if (ok) {
      setState(() {
        _solicitud = Solicitud(
          id            : _solicitud.id,
          lat           : _solicitud.lat,
          lng           : _solicitud.lng,
          notas         : _solicitud.notas,
          esParaOtro    : _solicitud.esParaOtro,
          tiempoEstimado: _solicitud.tiempoEstimado,
          fechaHora     : _solicitud.fechaHora,
          estadoActual  : nuevoEstado,
          ambulancia    : _solicitud.ambulancia,
          tipoEmergencia: _solicitud.tipoEmergencia,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content        : Text('Estado actualizado: $nuevoEstado'),
        backgroundColor: AppColors.success,
      ));
    } else {
      final err = context.read<ParamedicoSolicitudProvider>().error ?? 'Error';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content        : Text(err),
        backgroundColor: AppColors.error,
      ));
    }
  }

  String? _siguienteEstado() {
    final idx = _estadosOrden.indexOf(_solicitud.estadoActual);
    if (idx < 0 || idx >= _estadosOrden.length - 1) return null;
    return _estadosOrden[idx + 1];
  }

  @override
  Widget build(BuildContext context) {
    final tipo      = _solicitud.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';
    final emoji     = _solicitud.tipoEmergencia?['emoji']  as String? ?? '🚨';
    final fecha     = DateFormat('dd/MM/yyyy HH:mm').format(_solicitud.fechaHora);
    final punto     = LatLng(_solicitud.lat, _solicitud.lng);
    final siguiente = _siguienteEstado();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('$emoji $tipo',
          style: const TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
      ),
      body: Column(children: [
        // Mapa con ubicación del paciente
        SizedBox(
          height: 220,
          child: FlutterMap(
            options: MapOptions(initialCenter: punto, initialZoom: 15),
            children: [
              TileLayer(
                urlTemplate        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sosgo.app',
              ),
              MarkerLayer(markers: [
                Marker(
                  point : punto,
                  width : 50, height: 50,
                  child : Container(
                    decoration: const BoxDecoration(
                      color: AppColors.error, shape: BoxShape.circle),
                    child: const Icon(Icons.person_pin,
                      color: Colors.white, size: 28),
                  ),
                ),
              ]),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Estado actual
              _InfoCard(children: [
                _FilaInfo('Estado', _solicitud.estadoActual.replaceAll('_', ' '),
                  icono: Icons.flag_outlined,
                  color: AppColors.estadoColors[_solicitud.estadoActual]),
                _FilaInfo('Fecha', fecha, icono: Icons.calendar_today_outlined),
                if (_solicitud.tiempoEstimado != null)
                  _FilaInfo('Tiempo estimado',
                    '${_solicitud.tiempoEstimado} min',
                    icono: Icons.timer_outlined),
              ]),
              const SizedBox(height: 12),

              // Notas
              if (_solicitud.notas != null && _solicitud.notas!.isNotEmpty)
                _InfoCard(children: [
                  _FilaInfo('Notas del paciente', _solicitud.notas!,
                    icono: Icons.notes),
                ]),

              if (_solicitud.notas != null && _solicitud.notas!.isNotEmpty)
                const SizedBox(height: 12),

              // Coordenadas
              _InfoCard(children: [
                _FilaInfo('Latitud',  _solicitud.lat.toStringAsFixed(6),
                  icono: Icons.location_on_outlined),
                _FilaInfo('Longitud', _solicitud.lng.toStringAsFixed(6),
                  icono: Icons.location_on_outlined),
              ]),

              const SizedBox(height: 24),

              // Botón cambiar estado
              if (siguiente != null)
                ElevatedButton.icon(
                  onPressed: () => _cambiarEstado(siguiente),
                  icon : const Icon(Icons.arrow_forward),
                  label: Text(
                    'Marcar como: ${siguiente.replaceAll("_", " ")}',
                    style: const TextStyle(fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600, fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    padding        : const EdgeInsets.symmetric(vertical: 16),
                    shape          : RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),

              if (_solicitud.estadoActual != 'cancelada' &&
                  _solicitud.estadoActual != 'finalizada') ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _cambiarEstado('cancelada'),
                  icon : const Icon(Icons.cancel_outlined,
                    color: AppColors.error),
                  label: const Text('Cancelar emergencia',
                    style: TextStyle(fontFamily: 'Poppins',
                      color: AppColors.error, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side   : const BorderSide(color: AppColors.error),
                    shape  : RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      boxShadow   : const [BoxShadow(color: Color(0x0A000000),
        blurRadius: 6, offset: Offset(0, 2))],
    ),
    child: Column(children: children),
  );
}

class _FilaInfo extends StatelessWidget {
  final String   label;
  final String   valor;
  final IconData icono;
  final Color?   color;
  const _FilaInfo(this.label, this.valor,
      {required this.icono, this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(children: [
      Icon(icono, size: 18, color: color ?? AppColors.primary),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
            color: AppColors.textSecondary)),
        Text(valor,
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color ?? AppColors.textPrimary)),
      ]),
    ]),
  );
}
