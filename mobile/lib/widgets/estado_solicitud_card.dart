import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../core/models/solicitud.dart';

class EstadoSolicitudCard extends StatefulWidget {
  final Solicitud    solicitud;
  final VoidCallback onCancelar;

  const EstadoSolicitudCard({
    super.key,
    required this.solicitud,
    required this.onCancelar,
  });

  @override
  State<EstadoSolicitudCard> createState() => _EstadoSolicitudCardState();
}

class _EstadoSolicitudCardState extends State<EstadoSolicitudCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulso;
  late Animation<double>   _pulsoAnim;

  @override
  void initState() {
    super.initState();
    _pulso = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulsoAnim = Tween<double>(begin: 1.0, end: 1.06)
        .animate(CurvedAnimation(parent: _pulso, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  static const _etapas = ['pendiente', 'asignada', 'en_camino', 'en_escena', 'finalizada'];

  static const _labels = {
    'pendiente' : 'Buscando ambulancia…',
    'asignada'  : 'Ambulancia asignada',
    'en_camino' : '¡Ambulancia en camino!',
    'en_escena' : 'Paramédico en tu ubicación',
    'finalizada': 'Atendido correctamente',
    'cancelada' : 'Solicitud cancelada',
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
    final estado  = widget.solicitud.estadoActual;
    final color   = AppColors.estadoColors[estado] ?? AppColors.textSecondary;
    final enCamino = estado == 'en_camino';

    final card = Material(
      elevation    : 8,
      borderRadius : BorderRadius.circular(20),
      child: Container(
        padding    : const EdgeInsets.all(16),
        decoration : BoxDecoration(
          color       : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border      : Border.all(color: color.withValues(alpha: 0.35), width: 2),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Banner superior destacado cuando va en camino
          if (enCamino) _buildAmbulanciaEnCaminoBanner(color),
          if (enCamino) const SizedBox(height: 12),

          // Estado actual
          Row(children: [
            Container(
              padding   : const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(_iconos[estado] ?? Icons.info, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Solicitud #${widget.solicitud.id}',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                  color: AppColors.textSecondary)),
              Text(_labels[estado] ?? estado,
                style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                  fontWeight: FontWeight.w700, color: color)),
            ])),
            if (widget.solicitud.tiempoEstimado != null)
              Container(
                padding   : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color       : AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20)),
                child: Text('~${widget.solicitud.tiempoEstimado} min',
                  style: const TextStyle(fontFamily: 'Poppins',
                    color: AppColors.secondary, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
          ]),

          const SizedBox(height: 14),

          // Barra de progreso
          if (estado != 'cancelada') _buildProgressBar(estado),

          // Info ambulancia
          if (widget.solicitud.ambulancia != null) ...[
            const SizedBox(height: 12),
            _buildAmbulanciaInfo(widget.solicitud.ambulancia!),
          ],

          // Tiempo solicitud
          const SizedBox(height: 10),
          Text(
            'Solicitado: ${DateFormat('HH:mm').format(widget.solicitud.fechaHora)}',
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
              color: AppColors.textSecondary),
          ),

          // Botón cancelar
          if (['pendiente', 'asignada'].contains(estado)) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onCancelar,
                icon : const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Cancelar solicitud',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side : const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ]),
      ),
    );

    // Animación de pulso solo cuando va en camino
    if (enCamino) {
      return AnimatedBuilder(
        animation: _pulsoAnim,
        builder: (_, child) =>
            Transform.scale(scale: _pulsoAnim.value, child: child),
        child: card,
      );
    }
    return card;
  }

  Widget _buildAmbulanciaEnCaminoBanner(Color color) {
    return Container(
      width     : double.infinity,
      padding   : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient    : const LinearGradient(
          colors: [Color(0xFF7B1FA2), Color(0xFF4A148C)],
          begin : Alignment.centerLeft,
          end   : Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(children: [
        Icon(Icons.airport_shuttle, color: Colors.white, size: 22),
        SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('¡Ambulancia en camino!',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white,
                fontWeight: FontWeight.w800, fontSize: 14)),
            Text('Observa el mapa para ver su ubicación en tiempo real',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white70,
                fontSize: 11)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildProgressBar(String estadoActual) {
    final etapasActivas = _etapas.take(4).toList();
    final idxActual     = etapasActivas.indexOf(estadoActual).clamp(0, etapasActivas.length - 1);

    return Row(children: List.generate(etapasActivas.length, (i) {
      final activo   = i <= idxActual;
      final esActual = i == idxActual;
      return Expanded(child: Row(children: [
        AnimatedContainer(
          duration : const Duration(milliseconds: 400),
          width : 16, height: 16,
          decoration: BoxDecoration(
            shape : BoxShape.circle,
            color : activo ? AppColors.primary : AppColors.divider,
            border: esActual
                ? Border.all(color: AppColors.primary, width: 3)
                : null,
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
      padding   : const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color       : AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border      : Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        const Icon(Icons.airport_shuttle, color: AppColors.secondary, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(amb['nombre'] as String? ?? 'Ambulancia',
            style: const TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w600, fontSize: 13,
              color: AppColors.textPrimary)),
          Text('Placa: ${amb['placa'] as String? ?? '-'}',
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
              color: AppColors.textSecondary)),
        ])),
      ]),
    );
  }
}
