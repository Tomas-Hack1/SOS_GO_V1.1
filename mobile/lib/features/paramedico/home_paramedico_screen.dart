import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_paramedico_provider.dart';
import '../../core/providers/paramedico_solicitud_provider.dart';
import 'tab_solicitudes_paramedico.dart';
import 'tab_perfil_paramedico.dart';

class HomeParamedicoScreen extends StatefulWidget {
  const HomeParamedicoScreen({super.key});

  @override
  State<HomeParamedicoScreen> createState() => _HomeParamedicoScreenState();
}

class _HomeParamedicoScreenState extends State<HomeParamedicoScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final turno = context.read<AuthParamedicoProvider>().paramedico?.turnoActivo;
      final prov  = context.read<ParamedicoSolicitudProvider>();
      prov.cargarPendientes();
      if (turno != null) prov.iniciarEnvioGPS(turno);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: const [
          TabSolicitudesParamedico(),
          TabPerfilParamedico(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex        : _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        backgroundColor      : AppColors.surface,
        indicatorColor       : AppColors.secondary.withValues(alpha: 0.12),
        destinations         : const [
          NavigationDestination(
            icon        : Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment, color: AppColors.secondary),
            label       : 'Solicitudes',
          ),
          NavigationDestination(
            icon        : Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.secondary),
            label       : 'Mi Perfil',
          ),
        ],
      ),
    );
  }
}
