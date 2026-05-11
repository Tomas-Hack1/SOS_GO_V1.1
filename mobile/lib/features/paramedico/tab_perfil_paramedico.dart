import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_paramedico_provider.dart';
import '../../core/providers/paramedico_solicitud_provider.dart';
import '../auth/role_selection_screen.dart';

class TabPerfilParamedico extends StatelessWidget {
  const TabPerfilParamedico({super.key});

  @override
  Widget build(BuildContext context) {
    final paramedico = context.watch<AuthParamedicoProvider>().paramedico;
    final turno      = paramedico?.turnoActivo;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mi Perfil',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor          : AppColors.secondary,
        foregroundColor          : Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon     : const Icon(Icons.logout),
            tooltip  : 'Cerrar sesión',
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
      body: paramedico == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width : 90, height: 90,
                    decoration: const BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.local_hospital,
                      color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 12),
                  Text(paramedico.nombreCompleto,
                    style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 20, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
                  Text('@${paramedico.username}',
                    style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, color: AppColors.textSecondary)),
                  if (paramedico.especialidad != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color       : AppColors.secondary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(paramedico.especialidad!,
                        style: const TextStyle(fontFamily: 'Poppins',
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: AppColors.secondary)),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Datos personales
                  _SeccionCard(titulo: 'Información profesional', items: [
                    _Item(Icons.badge_outlined, 'Licencia',
                        paramedico.numLicencia),
                    _Item(Icons.phone_outlined, 'Teléfono',
                        paramedico.telefono),
                  ]),
                  const SizedBox(height: 16),

                  // Turno activo
                  _SeccionCard(titulo: 'Turno actual', items: turno == null
                    ? [_Item(Icons.no_transfer, 'Estado', 'Sin turno activo')]
                    : [
                        _Item(Icons.directions_car_outlined, 'Ambulancia',
                            turno.ambulanciaPlaca ?? '—'),
                        _Item(Icons.local_hospital_outlined, 'Tipo',
                            turno.ambulanciaTipo ?? '—'),
                        _Item(Icons.flag_outlined, 'Estado turno',
                            turno.estado),
                      ]),
                ],
              ),
            ),
    );
  }
}

class _SeccionCard extends StatelessWidget {
  final String      titulo;
  final List<_Item> items;
  const _SeccionCard({required this.titulo, required this.items});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow   : const [BoxShadow(color: Color(0x0A000000),
        blurRadius: 8, offset: Offset(0, 2))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(titulo,
          style: const TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w700, fontSize: 14,
            color: AppColors.secondary)),
      ),
      const Divider(height: 1),
      ...items.map((item) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(children: [
          Icon(item.icono, color: AppColors.secondary, size: 20),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.etiqueta,
              style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 11, color: AppColors.textSecondary)),
            Text(item.valor,
              style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 14, fontWeight: FontWeight.w500,
                color: AppColors.textPrimary)),
          ]),
        ]),
      )),
    ]),
  );
}

class _Item {
  final IconData icono;
  final String   etiqueta;
  final String   valor;
  const _Item(this.icono, this.etiqueta, this.valor);
}
