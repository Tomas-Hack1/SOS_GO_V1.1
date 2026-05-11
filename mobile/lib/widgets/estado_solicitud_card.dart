import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../core/models/solicitud.dart';

class EstadoSolicitudCard extends StatelessWidget {
  final Solicitud    solicitud;
  final VoidCallback onCancelar;

  const EstadoSolicitudCard({
    super.key,
    required this.solicitud,
    required this.onCancelar,
  });

  static const _etapas = [
    'pendiente', 'asignada', 'en_camino', 'en_escena', 'finalizada',
  ];

  static const _labels = {
    'pendiente' : 'Buscando ambulancia',
    'asignada'  : 'Ambulancia asignada',
    'en_camino' : 'En camino',
    'en_escena' : 'Llegó a tu ubicación',
    'finalizada': 'Atendido',
    'cancelada' : 'Cancelada',
  };

  static const _iconos = {
    'pendiente' : Icons.hourglass_empty,
    'asignada'  : Icons.local_hospital,
    'en_camino' : Icons.airport_shuttle,
    'en_escena' : Icons.medical_services,
    'finalizada': Icons.check_circle,
    'cancelada' : Icons.cancel,
  };

  @override
  Widget build(BuildContext context) {
    final estado = solicitud.estadoActual;
    final color  = AppColors.estadoColors[estado] ?? AppColors.textSecondary;

    return Material(
      elevation    : 8,
      borderRadius : BorderRadius.circular(20),
      child: Container(
        padding     : const EdgeInsets.all(16),
        decoration  : BoxDecoration(
          color        : AppColors.surface,
          borderRadius : BorderRadius.circular(20),
          border       : Border.all(color: color.withValues(alpha:0.3), width: 2),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Estado actual
          Row(children: [
            Container(
              padding    : const EdgeInsets.all(8),
              decoration : BoxDecoration(color: color.withValues(alpha:0.1), shape: BoxShape.circle),
              child      : Icon(_iconos[estado] ?? Icons.info, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Solicitud #${solicitud.id}',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary)),
              Text(_labels[estado] ?? estado,
                style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700,
                  color: color)),
            ])),
            if (solicitud.tiempoEstimado != null)
              Container(
                padding    : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration : BoxDecoration(color: AppColors.secondary.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(20)),
                child: Text('~${solicitud.tiempoEstimado} min',
                  style: TextStyle(fontFamily: 'Poppins', color: AppColors.secondary,
                    fontWeight: FontWeight.w700, fontSize: 13)),
              ),
          ]),

          const SizedBox(height: 14),

          // Barra de progreso de etapas
          if (estado != 'cancelada') _buildProgressBar(estado),

          // Info ambulancia
          if (solicitud.ambulancia != null) ...[
            const SizedBox(height: 12),
            _buildAmbulanciaInfo(solicitud.ambulancia!),
          ],

          // Tiempo solicitud
          const SizedBox(height: 10),
          Text(
            'Solicitado: ${DateFormat('HH:mm').format(solicitud.fechaHora)}',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondary),
          ),

          // Botón cancelar
          if (['pendiente', 'asignada'].contains(estado)) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed : onCancelar,
                icon      : const Icon(Icons.cancel_outlined, size: 18),
                label     : Text('Cancelar solicitud',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                style     : OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _buildProgressBar(String estadoActual) {
    final etapasActivas = _etapas.take(4).toList(); // sin finalizada en la barra
    final idxActual     = etapasActivas.indexOf(estadoActual).clamp(0, etapasActivas.length - 1);

    return Row(children: List.generate(etapasActivas.length, (i) {
      final activo   = i <= idxActual;
      final esActual = i == idxActual;
      return Expanded(child: Row(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width : 16, height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: activo ? AppColors.primary : AppColors.divider,
            border: esActual ? Border.all(color: AppColors.primary, width: 3) : null,
          ),
          child: activo && !esActual
            ? const Icon(Icons.check, color: Colors.white, size: 10)
            : null,
        ),
        if (i < etapasActivas.length - 1)
          Expanded(child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            height: 3,
            color: i < idxActual ? AppColors.primary : AppColors.divider,
          )),
      ]));
    }));
  }

  Widget _buildAmbulanciaInfo(Map<String, dynamic> amb) {
    return Container(
      padding    : const EdgeInsets.all(10),
      decoration : BoxDecoration(
        color        : AppColors.secondary.withValues(alpha:0.05),
        borderRadius : BorderRadius.circular(10),
        border       : Border.all(color: AppColors.secondary.withValues(alpha:0.2)),
      ),
      child: Row(children: [
        const Icon(Icons.airport_shuttle, color: AppColors.secondary, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(amb['nombre'] ?? 'Ambulancia', style: TextStyle(fontFamily: 'Poppins', 
            fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary)),
          Text('Placa: ${amb['placa'] ?? '-'}',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.textSecondary)),
        ])),
      ]),
    );
  }
}
