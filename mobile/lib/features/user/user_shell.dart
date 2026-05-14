import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/solicitud_provider.dart';
import '../splash/profile_selection_screen.dart';
import 'guia_pa_screen.dart';
import 'historial_medico_screen.dart';
import 'perfil_screen.dart';
import 'principal_screen.dart';

class UserShell extends StatefulWidget {
  const UserShell({super.key});

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _index = 0;

  static const _tabs = [
    _Tab(label: 'Principal',        icon: Icons.home_outlined,      activeIcon: Icons.home),
    _Tab(label: 'Historial Medico', icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today),
    _Tab(label: 'Guia de P.A',      icon: Icons.medical_services_outlined, activeIcon: Icons.medical_services),
    _Tab(label: 'Perfil',           icon: Icons.person_outline,     activeIcon: Icons.person),
  ];

  void _mostrarNotificaciones(BuildContext ctx, SolicitudProvider prov) {
    prov.marcarTodasLeidas();
    showModalBottomSheet(
      context           : ctx,
      isScrollControlled: true,
      backgroundColor   : Colors.transparent,
      builder: (_) => _NotificacionesSheet(notificaciones: prov.notificaciones),
    );
  }

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    final nav  = Navigator.of(context);
    final ok   = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title  : const Text('Cerrar sesión'),
        content: const Text('¿Deseas cerrar tu sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí',
              style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok == true) {
      await auth.logout();
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ProfileSelectionScreen()),
        (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation      : 0,
        leading: Builder(builder: (ctx) => IconButton(
          icon    : const Icon(Icons.menu, color: Colors.white),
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
          Consumer<SolicitudProvider>(
            builder: (_, prov, __) => Badge(
              isLabelVisible: prov.noLeidas > 0,
              label: Text(
                '${prov.noLeidas}',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
              ),
              child: IconButton(
                icon    : const Icon(Icons.notifications_none, color: Colors.white),
                tooltip : 'Notificaciones',
                onPressed: () => _mostrarNotificaciones(context, prov),
              ),
            ),
          ),
          IconButton(
            icon    : const Icon(Icons.logout, color: Colors.white),
            tooltip : 'Cerrar sesión',
            onPressed: () => _logout(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: _buildDrawer(auth),
      body: IndexedStack(
        index: _index,
        children: const [
          PrincipalScreen(),
          HistorialMedicoScreen(),
          GuiaPaScreen(),
          PerfilScreen(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _index,
        tabs        : _tabs,
        onTap       : (i) => setState(() => _index = i),
      ),
    );
  }

  Widget _buildDrawer(AuthProvider auth) => Drawer(
    child: ListView(padding: EdgeInsets.zero, children: [
      UserAccountsDrawerHeader(
        decoration       : const BoxDecoration(color: AppColors.primary),
        accountName      : Text(auth.usuario?.nombreCompleto ?? '',
          style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        accountEmail     : Text(auth.usuario?.email ?? '',
          style: const TextStyle(fontFamily: 'Poppins')),
        currentAccountPicture: CircleAvatar(
          backgroundColor: Colors.white,
          child: Text(
            (auth.usuario?.nombre.isNotEmpty == true)
                ? auth.usuario!.nombre[0].toUpperCase() : 'U',
            style: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w700,
              fontSize: 24, color: AppColors.primary)),
        ),
      ),
      ListTile(
        leading  : const Icon(Icons.home),
        title    : const Text('Principal', style: TextStyle(fontFamily: 'Poppins')),
        onTap    : () { setState(() => _index = 0); Navigator.pop(context); },
      ),
      ListTile(
        leading  : const Icon(Icons.history),
        title    : const Text('Historial Médico', style: TextStyle(fontFamily: 'Poppins')),
        onTap    : () { setState(() => _index = 1); Navigator.pop(context); },
      ),
      ListTile(
        leading  : const Icon(Icons.medical_services),
        title    : const Text('Guía de P.A', style: TextStyle(fontFamily: 'Poppins')),
        onTap    : () { setState(() => _index = 2); Navigator.pop(context); },
      ),
      ListTile(
        leading  : const Icon(Icons.person),
        title    : const Text('Mi Perfil', style: TextStyle(fontFamily: 'Poppins')),
        onTap    : () { setState(() => _index = 3); Navigator.pop(context); },
      ),
      const Divider(),
      ListTile(
        leading  : const Icon(Icons.logout, color: AppColors.error),
        title    : const Text('Cerrar sesión',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.error)),
        onTap    : () async {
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

// ── Bottom nav ────────────────────────────────────────────────────────────────

class _Tab {
  final String   label;
  final IconData icon;
  final IconData activeIcon;
  const _Tab({required this.label, required this.icon, required this.activeIcon});
}

class _BottomNav extends StatelessWidget {
  final int          currentIndex;
  final List<_Tab>   tabs;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      child: SafeArea(
        child: Row(
          children: List.generate(tabs.length, (i) {
            final selected = i == currentIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      selected ? tabs[i].activeIcon : tabs[i].icon,
                      color: selected ? Colors.white : Colors.white54,
                      size : selected ? 26 : 22,
                    ),
                    const SizedBox(height: 3),
                    Text(tabs[i].label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize  : 9,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                        color     : selected ? Colors.white : Colors.white54,
                      )),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ── Panel de notificaciones ───────────────────────────────────────────────────

class _NotificacionesSheet extends StatelessWidget {
  final List<NotificacionApp> notificaciones;
  const _NotificacionesSheet({required this.notificaciones});

  String _tiempoRelativo(DateTime fecha) {
    final diff = DateTime.now().difference(fecha);
    if (diff.inMinutes < 1)  return 'Ahora mismo';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24)   return 'Hace ${diff.inHours} h';
    return 'Hace ${diff.inDays} día(s)';
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize    : 0.35,
      maxChildSize    : 0.90,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color       : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2))),
          ),
          // Encabezado
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(children: [
              Icon(Icons.notifications, color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Text('Notificaciones',
                style: TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: 16)),
            ]),
          ),
          const Divider(height: 1),
          // Lista
          Expanded(
            child: notificaciones.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_none,
                        size: 54, color: Colors.black26),
                      SizedBox(height: 12),
                      Text('Sin notificaciones',
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 14,
                          color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : ListView.separated(
                  controller: ctrl,
                  padding   : const EdgeInsets.symmetric(vertical: 8),
                  itemCount : notificaciones.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
                  itemBuilder: (_, i) {
                    final n = notificaciones[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: n.color.withValues(alpha: 0.12),
                        child: Icon(n.icono, color: n.color, size: 22),
                      ),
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
                          Text(_tiempoRelativo(n.fechaHora),
                            style: TextStyle(
                              fontFamily: 'Poppins', fontSize: 10,
                              color: n.color)),
                        ],
                      ),
                      isThreeLine: true,
                    );
                  },
                ),
          ),
        ]),
      ),
    );
  }
}
