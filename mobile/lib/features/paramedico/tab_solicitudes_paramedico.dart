import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/solicitud.dart';
import '../../core/models/paramedico.dart';
import '../../core/providers/auth_paramedico_provider.dart';
import '../../core/providers/paramedico_solicitud_provider.dart';
import '../auth/role_selection_screen.dart';
import 'mapa_respuesta_screen.dart';

class TabSolicitudesParamedico extends StatelessWidget {
  const TabSolicitudesParamedico({super.key});

  @override
  Widget build(BuildContext context) {
    final prov       = context.watch<ParamedicoSolicitudProvider>();
    final paramedico = context.watch<AuthParamedicoProvider>().paramedico;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Solicitudes Pendientes',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor   : AppColors.secondary,
        foregroundColor   : Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon   : const Icon(Icons.refresh),
            onPressed: prov.cargarPendientes,
          ),
          IconButton(
            icon   : const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              context.read<ParamedicoSolicitudProvider>().detenerEnvioGPS();
              await context.read<AuthParamedicoProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner turno activo
          if (paramedico?.turnoActivo != null)
            _TurnoBanner(turno: paramedico!.turnoActivo!),

          // Lista solicitudes
          Expanded(
            child: prov.loading
                ? const Center(child: CircularProgressIndicator(
                    color: AppColors.secondary))
                : prov.error != null
                    ? _buildError(context, prov)
                    : prov.pendientes.isEmpty
                        ? _buildVacio()
                        : RefreshIndicator(
                            onRefresh: prov.cargarPendientes,
                            child: ListView.separated(
                              padding        : const EdgeInsets.all(16),
                              itemCount      : prov.pendientes.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder    : (ctx, i) =>
                                _SolicitudPendienteCard(
                                 solicitud: prov.pendientes[i],
                                 onTap: () {
                                    // 1. Inyectar la solicitud en el estado global
                                    prov.seleccionarSolicitud(prov.pendientes[i]);
          
                                    // 2. Navegar a la pantalla del mapa
                                    Navigator.push(ctx,
                                     MaterialPageRoute(builder: (_) => const MapaRespuestaScreen()),
                                    );
                                 },
                              ),
                           ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildVacio() => const Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.check_circle_outline, size: 64, color: AppColors.success),
      SizedBox(height: 16),
      Text('Sin solicitudes pendientes',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
          fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      SizedBox(height: 8),
      Text('Todas las emergencias están atendidas',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
          color: AppColors.textHint)),
    ]),
  );

  Widget _buildError(BuildContext ctx, ParamedicoSolicitudProvider prov) =>
      Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: 12),
          Text(prov.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Poppins', color: AppColors.error)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: prov.cargarPendientes,
            style    : ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary),
            child: const Text('Reintentar'),
          ),
        ]),
      );
}

class _TurnoBanner extends StatelessWidget {
  final TurnoActivo turno;
  const _TurnoBanner({required this.turno});

  @override
  Widget build(BuildContext context) {
    return Container(
      width  : double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color  : AppColors.success.withValues(alpha: 0.1),
      child  : Row(children: [
        const Icon(Icons.directions_car, color: AppColors.success, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Turno activo — Ambulancia: ${turno.ambulanciaPlaca ?? "—"}',
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
              fontWeight: FontWeight.w600, color: AppColors.success),
          ),
        ),
      ]),
    );
  }
}

class _SolicitudPendienteCard extends StatelessWidget {
  final Solicitud    solicitud;
  final VoidCallback onTap;
  const _SolicitudPendienteCard(
      {required this.solicitud, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tipo  = solicitud.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';
    final emoji = solicitud.tipoEmergencia?['emoji']  as String? ?? '🚨';
    final fecha = DateFormat('dd/MM HH:mm').format(solicitud.fechaHora);

    return Material(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap       : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width : 52, height: 52,
              decoration: BoxDecoration(
                color       : AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(emoji,
                style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tipo,
                    style: const TextStyle(fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700, fontSize: 15,
                      color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.access_time, size: 13,
                      color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(fecha,
                      style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 12, color: AppColors.textSecondary)),
                  ]),
                  if (solicitud.notas != null &&
                      solicitud.notas!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(solicitud.notas!,
                      style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 12, color: AppColors.textSecondary),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ]),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ]),
        ),
      ),
    );
  }
}
