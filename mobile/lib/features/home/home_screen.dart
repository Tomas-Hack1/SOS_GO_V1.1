import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../perfil/perfil_screen.dart';
import 'tab_inicio.dart';
import 'tab_historial.dart';
import 'tab_guias.dart';
import 'tab_info.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  static const _tabs = [
    TabInicio(),
    TabHistorial(),
    TabGuias(),
    TabInfo(),
    PerfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex        : _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        backgroundColor      : AppColors.surface,
        indicatorColor       : AppColors.primary.withValues(alpha: 0.12),
        labelBehavior        : NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon        : Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppColors.primary),
            label       : 'Inicio',
          ),
          NavigationDestination(
            icon        : Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: AppColors.primary),
            label       : 'Historial',
          ),
          NavigationDestination(
            icon        : Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: AppColors.primary),
            label       : 'Guías AP',
          ),
          NavigationDestination(
            icon        : Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info, color: AppColors.primary),
            label       : 'Info',
          ),
          NavigationDestination(
            icon        : Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label       : 'Perfil',
          ),
        ],
      ),
    );
  }
}
