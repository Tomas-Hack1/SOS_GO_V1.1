import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/providers/paramedic_provider.dart';
import '../splash/profile_selection_screen.dart';
import 'active_service_screen.dart';
import 'paramedic_home_screen.dart';
import 'patient_profile_screen.dart';

class ParamedicShell extends StatefulWidget {
  const ParamedicShell({super.key});

  @override
  State<ParamedicShell> createState() => _ParamedicShellState();
}

class _ParamedicShellState extends State<ParamedicShell> {
  int _index = 0;

  static const _labels = [
    'Principal',
    'Historial\nPaciente',
    'Servicio',
    'Perfil',
  ];

  static const _icons = [
    Icons.home_outlined,
    Icons.calendar_today_outlined,
    Icons.medical_services_outlined,
    Icons.person_outline,
  ];

  static const _activeIcons = [
    Icons.home,
    Icons.calendar_today,
    Icons.medical_services,
    Icons.person,
  ];

  void _mostrarNotificaciones(BuildContext ctx, ParamedicProvider prov) {
    prov.marcarTodasLeidas();
    showModalBottomSheet(
      context           : ctx,
      isScrollControlled: true,
      backgroundColor   : Colors.transparent,
      builder: (_) => _NotificacionesParamedicSheet(
        notificaciones: prov.notificaciones),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ParamedicProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F0EC),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation      : 0,
        leading: Builder(builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        )),
        title: RichText(
          text: const TextSpan(children: [
            TextSpan(text: 'SOS',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w900,
                fontSize: 20, color: Colors.white)),
            TextSpan(text: ' Go',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w900,
                fontSize: 20, color: Color(0xFF76C442))),
          ]),
        ),
        actions: [
          Consumer<ParamedicProvider>(
            builder: (_, prov, __) => Badge(
              isLabelVisible: prov.noLeidas > 0,
              label: Text('${prov.noLeidas}',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
              child: IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                onPressed: () => _mostrarNotificaciones(context, prov),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: _buildDrawer(auth),
      body: _buildBody(prov),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody(ParamedicProvider prov) {
    switch (_index) {
      case 0: return const ParamedicHomeScreen();
      case 1: return _buildHistorialPaciente(prov);
      case 2: return prov.solicitudActiva != null
          ? const ActiveServiceScreen()
          : _emptyState('Sin servicio activo',
              'Acepta una emergencia para ver el mapa de ruta.');
      default: return _buildPerfilScreen();
    }
  }

  Widget _buildHistorialPaciente(ParamedicProvider prov) {
    // Si hay servicio activo, mostrar historial del paciente actual
    if (prov.historialPaciente != null && prov.solicitudActiva != null) {
      return PatientProfileScreen(
        nombrePaciente: prov.solicitudActiva!.nombrePaciente,
        historial     : prov.historialPaciente!,
        tipoSangre    : prov.solicitudActiva!.usuario?['tipo_sangre'] as String?,
      );
    }
    // Si no hay servicio activo, mostrar historial de servicios completados
    final servicios = prov.historialServicios;
    if (servicios.isEmpty) {
      return _emptyState(
        'Sin servicios completados',
        'Aquí aparecerá el registro de cada emergencia atendida.',
      );
    }
    return _HistorialServiciosView(servicios: servicios);
  }

  Widget _buildPerfilScreen() {
    final usuario = context.read<AuthProvider>().usuario;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        const SizedBox(height: 20),
        CircleAvatar(
          radius         : 44,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: const Icon(Icons.person, color: AppColors.primary, size: 44),
        ),
        const SizedBox(height: 16),
        Text(usuario?.nombreCompleto ?? '---',
          style: const TextStyle(
            fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 20)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text('Paramédico',
            style: TextStyle(
              fontFamily: 'Poppins', color: AppColors.primary,
              fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        const SizedBox(height: 24),
        _InfoTile(icon: Icons.email_outlined,    label: 'Email',     value: usuario?.email    ?? '---'),
        _InfoTile(icon: Icons.phone_outlined,    label: 'Teléfono',  value: usuario?.telefono ?? '---'),
        _InfoTile(icon: Icons.badge_outlined,    label: 'Documento', value: '${usuario?.tipoDoc ?? ''} ${usuario?.numDoc ?? '---'}'),
        _InfoTile(icon: Icons.water_drop_outlined, label: 'Tipo Sangre', value: usuario?.tipoSangre ?? '---'),
      ]),
    );
  }

  Widget _emptyState(String title, String subtitle) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.info_outline, color: AppColors.textHint, size: 56),
        const SizedBox(height: 16),
        Text(title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Poppins', fontWeight: FontWeight.w700,
            fontSize: 17, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Text(subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 13,
            color: AppColors.textHint)),
      ]),
    ),
  );

  Widget _buildBottomNav() => Container(
    decoration: const BoxDecoration(
      color    : AppColors.primary,
      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
    ),
    child: SafeArea(
      child: Row(
        children: List.generate(_labels.length, (i) {
          final sel = i == _index;
          return Expanded(
            child: GestureDetector(
              onTap    : () => setState(() => _index = i),
              behavior : HitTestBehavior.opaque,
              child    : Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    sel ? _activeIcons[i] : _icons[i],
                    color: sel ? Colors.white : Colors.white54,
                    size : sel ? 26 : 22,
                  ),
                  const SizedBox(height: 3),
                  Text(_labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize  : 9,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      color     : sel ? Colors.white : Colors.white54,
                    )),
                ]),
              ),
            ),
          );
        }),
      ),
    ),
  );

  Widget _buildDrawer(AuthProvider auth) => Drawer(
    child: ListView(padding: EdgeInsets.zero, children: [
      UserAccountsDrawerHeader(
        decoration     : const BoxDecoration(color: Color(0xFF0D1B2A)),
        accountName    : Text(auth.usuario?.nombreCompleto ?? '',
          style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        accountEmail   : Text('Paramédico',
          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white70)),
        currentAccountPicture: const CircleAvatar(
          backgroundColor: AppColors.primary,
          child          : Icon(Icons.airport_shuttle, color: Colors.white, size: 28),
        ),
      ),
      ListTile(
        leading : const Icon(Icons.home),
        title   : const Text('Principal', style: TextStyle(fontFamily: 'Poppins')),
        onTap   : () { setState(() => _index = 0); Navigator.pop(context); },
      ),
      const Divider(),
      ListTile(
        leading : const Icon(Icons.logout, color: AppColors.error),
        title   : const Text('Cerrar sesión',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.error)),
        onTap   : () async {
          Navigator.pop(context);
          await context.read<AuthProvider>().logout();
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => const ProfileSelectionScreen()),
              (_) => false);
          }
        },
      ),
    ]),
  );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    margin    : const EdgeInsets.only(bottom: 10),
    padding   : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color       : Colors.white,
      borderRadius: BorderRadius.circular(12),
      border      : Border.all(color: AppColors.divider),
    ),
    child: Row(children: [
      Icon(icon, color: AppColors.primary, size: 20),
      const SizedBox(width: 12),
      Text('$label: ',
        style: const TextStyle(
          fontFamily: 'Poppins', fontWeight: FontWeight.w700,
          fontSize: 13, color: AppColors.textSecondary)),
      Expanded(child: Text(value,
        style: const TextStyle(
          fontFamily: 'Poppins', fontWeight: FontWeight.w600,
          fontSize: 13))),
    ]),
  );
}

// ── Panel de notificaciones del paramédico ────────────────────────────────────

class _NotificacionesParamedicSheet extends StatelessWidget {
  final List<NotificacionParamedico> notificaciones;
  const _NotificacionesParamedicSheet({required this.notificaciones});

  String _tiempo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1)  return 'Ahora mismo';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours   < 24) return 'Hace ${diff.inHours} h';
    return 'Hace ${diff.inDays} día(s)';
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize    : 0.3,
      maxChildSize    : 0.85,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color       : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2))),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(children: [
              Icon(Icons.notifications_active,
                color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Text('Alertas de emergencia',
                style: TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: 16)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: notificaciones.isEmpty
              ? const Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.notifications_none,
                      size: 54, color: Colors.black26),
                    SizedBox(height: 12),
                    Text('Sin alertas nuevas',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 14,
                        color: AppColors.textSecondary)),
                  ]))
              : ListView.separated(
                  controller: ctrl,
                  padding   : const EdgeInsets.symmetric(vertical: 8),
                  itemCount : notificaciones.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 72),
                  itemBuilder: (_, i) {
                    final n = notificaciones[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.12),
                        child: const Icon(Icons.emergency,
                          color: AppColors.primary, size: 22)),
                      title: Text(n.titulo,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: n.leida
                              ? FontWeight.w500 : FontWeight.w700,
                          fontSize: 13)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.cuerpo,
                            style: const TextStyle(
                              fontFamily: 'Poppins', fontSize: 12,
                              color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(_tiempo(n.fechaHora),
                            style: const TextStyle(
                              fontFamily: 'Poppins', fontSize: 10,
                              color: AppColors.primary)),
                        ],
                      ),
                      isThreeLine: true,
                    );
                  }),
          ),
        ]),
      ),
    );
  }
}

// ── Vista de historial de servicios completados ───────────────────────────────

class _HistorialServiciosView extends StatelessWidget {
  final List<ServicioCompletado> servicios;
  const _HistorialServiciosView({required this.servicios});

  Color _color(String estado) {
    switch (estado) {
      case 'estable'  : return AppColors.success;
      case 'critico'  : return AppColors.warning;
      case 'fallecido': return AppColors.error;
      default         : return AppColors.textSecondary;
    }
  }

  IconData _icono(String estado) {
    switch (estado) {
      case 'estable'  : return Icons.check_circle;
      case 'critico'  : return Icons.warning_amber_rounded;
      case 'fallecido': return Icons.cancel;
      default         : return Icons.help_outline;
    }
  }

  String _formato(DateTime d) =>
      '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}  '
      '${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding    : const EdgeInsets.all(16),
      itemCount  : servicios.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final s     = servicios[i];
        final color = _color(s.estadoPaciente);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color       : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow   : [BoxShadow(
              color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)],
          ),
          child: Row(children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(_icono(s.estadoPaciente), color: color, size: 22)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.nombrePaciente,
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700, fontSize: 14)),
                Text(s.tipoEmergencia,
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: AppColors.textSecondary)),
                Text(_formato(s.fechaHora),
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 10, color: AppColors.textHint)),
                if (s.notas != null && s.notas!.isNotEmpty)
                  Text('Nota: ${s.notas}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 11, fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary)),
              ],
            )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8)),
              child: Text(s.estadoPaciente.toUpperCase(),
                style: TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700, fontSize: 10, color: color)),
            ),
          ]),
        );
      },
    );
  }
}
