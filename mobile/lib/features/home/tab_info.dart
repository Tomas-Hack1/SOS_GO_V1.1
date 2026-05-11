import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/estacion.dart';
import '../../core/models/tipo_ambulancia.dart';
import '../../core/models/tipo_emergencia.dart';
import '../../core/services/estacion_service.dart';
import '../../core/services/solicitud_service.dart';
import '../../core/services/tipo_ambulancia_service.dart';

class TabInfo extends StatefulWidget {
  const TabInfo({super.key});

  @override
  State<TabInfo> createState() => _TabInfoState();
}

class _TabInfoState extends State<TabInfo> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  List<Estacion>       _estaciones      = [];
  List<TipoAmbulancia> _tiposAmbulancia = [];
  List<TipoEmergencia> _tiposEmergencia = [];

  bool    _loadingEstaciones      = true;
  bool    _loadingTiposAmbulancia = true;
  bool    _loadingTiposEmergencia = true;

  String? _errorEstaciones;
  String? _errorTiposAmbulancia;
  String? _errorTiposEmergencia;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _cargarTodo();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _cargarTodo() {
    _cargarEstaciones();
    _cargarTiposAmbulancia();
    _cargarTiposEmergencia();
  }

  Future<void> _cargarEstaciones() async {
    setState(() { _loadingEstaciones = true; _errorEstaciones = null; });
    try {
      final data = await EstacionService.getAll();
      setState(() { _estaciones = data; _loadingEstaciones = false; });
    } catch (e) {
      setState(() {
        _errorEstaciones = e.toString().replaceFirst('Exception: ', '');
        _loadingEstaciones = false;
      });
    }
  }

  Future<void> _cargarTiposAmbulancia() async {
    setState(() { _loadingTiposAmbulancia = true; _errorTiposAmbulancia = null; });
    try {
      final data = await TipoAmbulanciaService.getAll();
      setState(() { _tiposAmbulancia = data; _loadingTiposAmbulancia = false; });
    } catch (e) {
      setState(() {
        _errorTiposAmbulancia = e.toString().replaceFirst('Exception: ', '');
        _loadingTiposAmbulancia = false;
      });
    }
  }

  Future<void> _cargarTiposEmergencia() async {
    setState(() { _loadingTiposEmergencia = true; _errorTiposEmergencia = null; });
    try {
      final data = await SolicitudService.getTiposEmergencia();
      setState(() { _tiposEmergencia = data; _loadingTiposEmergencia = false; });
    } catch (e) {
      setState(() {
        _errorTiposEmergencia = e.toString().replaceFirst('Exception: ', '');
        _loadingTiposEmergencia = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Información',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor          : AppColors.primary,
        foregroundColor          : Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon   : const Icon(Icons.refresh),
            onPressed: _cargarTodo,
            tooltip: 'Recargar todo',
          ),
        ],
        bottom: TabBar(
          controller          : _tabCtrl,
          indicatorColor      : Colors.white,
          labelColor          : Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle          : const TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w600, fontSize: 12),
          tabs: const [
            Tab(icon: Icon(Icons.local_fire_department_outlined, size: 20),
              text: 'Emergencias'),
            Tab(icon: Icon(Icons.local_hospital_outlined, size: 20),
              text: 'Ambulancias'),
            Tab(icon: Icon(Icons.location_city_outlined, size: 20),
              text: 'Estaciones'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _TabLista(
            loading : _loadingTiposEmergencia,
            error   : _errorTiposEmergencia,
            vacio   : _tiposEmergencia.isEmpty,
            onRetry : _cargarTiposEmergencia,
            child   : ListView.separated(
              padding        : const EdgeInsets.all(16),
              itemCount      : _tiposEmergencia.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder    : (_, i) =>
                  _EmergenciaCard(tipo: _tiposEmergencia[i]),
            ),
          ),
          _TabLista(
            loading : _loadingTiposAmbulancia,
            error   : _errorTiposAmbulancia,
            vacio   : _tiposAmbulancia.isEmpty,
            onRetry : _cargarTiposAmbulancia,
            child   : ListView.separated(
              padding        : const EdgeInsets.all(16),
              itemCount      : _tiposAmbulancia.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder    : (_, i) =>
                  _AmbulanciaCard(tipo: _tiposAmbulancia[i]),
            ),
          ),
          _TabEstaciones(
            estaciones: _estaciones,
            loading   : _loadingEstaciones,
            error     : _errorEstaciones,
            onRetry   : _cargarEstaciones,
          ),
        ],
      ),
    );
  }
}

// ── Wrapper genérico con estados loading / error / vacío ──────────────────
class _TabLista extends StatelessWidget {
  final bool     loading;
  final String?  error;
  final bool     vacio;
  final VoidCallback onRetry;
  final Widget   child;

  const _TabLista({
    required this.loading,
    required this.error,
    required this.vacio,
    required this.onRetry,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textHint),
            const SizedBox(height: 16),
            const Text('No se pudo cargar la información',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                color: AppColors.textHint)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon : const Icon(Icons.refresh),
              label: const Text('Reintentar',
                style: TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ]),
        ),
      );
    }
    if (vacio) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.inbox_outlined, size: 56, color: AppColors.textHint),
          const SizedBox(height: 16),
          const Text('Sin datos registrados',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
              fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon : const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white),
          ),
        ]),
      );
    }
    return RefreshIndicator(onRefresh: () async => onRetry(), child: child);
  }
}

// ── Tab Tipos de Emergencia ───────────────────────────────────────────────
class _EmergenciaCard extends StatelessWidget {
  final TipoEmergencia tipo;
  const _EmergenciaCard({required this.tipo});

  @override
  Widget build(BuildContext context) {
    final color = tipo.prioridad == 1
        ? AppColors.error
        : tipo.prioridad == 2 ? AppColors.warning : AppColors.success;

    return Container(
      padding   : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color       : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border      : Border(left: BorderSide(color: color, width: 4)),
        boxShadow   : const [BoxShadow(color: Color(0x0A000000),
          blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(children: [
        Text(tipo.emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tipo.nombre,
              style: const TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w700, fontSize: 15,
                color: AppColors.textPrimary)),
            if (tipo.descripcion != null && tipo.descripcion!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(tipo.descripcion!,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                  color: AppColors.textSecondary)),
            ],
          ]),
        ),
        Container(
          padding   : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color       : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('P${tipo.prioridad}',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 12,
              fontWeight: FontWeight.w700, color: color)),
        ),
      ]),
    );
  }
}

// ── Tab Tipos de Ambulancia ───────────────────────────────────────────────
class _AmbulanciaCard extends StatelessWidget {
  final TipoAmbulancia tipo;
  const _AmbulanciaCard({required this.tipo});

  @override
  Widget build(BuildContext context) => Container(
    padding   : const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      boxShadow   : const [BoxShadow(color: Color(0x0A000000),
        blurRadius: 6, offset: Offset(0, 2))],
    ),
    child: Row(children: [
      Container(
        width : 56, height: 56,
        decoration: BoxDecoration(
          color       : AppColors.secondary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(child: Text(tipo.emoji,
          style: const TextStyle(fontSize: 28))),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(tipo.nombre,
                style: const TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700, fontSize: 14,
                  color: AppColors.textPrimary)),
            ),
            if (tipo.sigla.isNotEmpty)
              Container(
                padding   : const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color       : AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(tipo.sigla,
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.secondary)),
              ),
          ]),
          if (tipo.descripcion.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(tipo.descripcion,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                color: AppColors.textSecondary)),
          ],
        ]),
      ),
    ]),
  );
}

// ── Tab Estaciones ────────────────────────────────────────────────────────
class _TabEstaciones extends StatefulWidget {
  final List<Estacion> estaciones;
  final bool           loading;
  final String?        error;
  final VoidCallback   onRetry;
  const _TabEstaciones({
    required this.estaciones,
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  @override
  State<_TabEstaciones> createState() => _TabEstacionesState();
}

class _TabEstacionesState extends State<_TabEstaciones> {
  bool _mostrarMapa = false;

  @override
  Widget build(BuildContext context) {
    return _TabLista(
      loading : widget.loading,
      error   : widget.error,
      vacio   : widget.estaciones.isEmpty,
      onRetry : widget.onRetry,
      child   : Column(children: [
        // Toggle lista / mapa
        Container(
          color  : AppColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child  : SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false,
                icon : Icon(Icons.list, size: 18),
                label: Text('Lista',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12))),
              ButtonSegment(value: true,
                icon : Icon(Icons.map_outlined, size: 18),
                label: Text('Mapa',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12))),
            ],
            selected           : {_mostrarMapa},
            onSelectionChanged : (s) =>
                setState(() => _mostrarMapa = s.first),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.selected)
                    ? AppColors.primary : Colors.transparent),
            ),
          ),
        ),
        Expanded(
          child: _mostrarMapa
              ? _MapaEstaciones(estaciones: widget.estaciones)
              : ListView.separated(
                  padding        : const EdgeInsets.all(16),
                  itemCount      : widget.estaciones.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder    : (_, i) =>
                      _EstacionCard(estacion: widget.estaciones[i]),
                ),
        ),
      ]),
    );
  }
}

class _EstacionCard extends StatelessWidget {
  final Estacion estacion;
  const _EstacionCard({required this.estacion});

  @override
  Widget build(BuildContext context) => Container(
    padding   : const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      boxShadow   : const [BoxShadow(color: Color(0x0A000000),
        blurRadius: 6, offset: Offset(0, 2))],
    ),
    child: Row(children: [
      Container(
        width : 48, height: 48,
        decoration: BoxDecoration(
          color       : AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.local_hospital,
          color: AppColors.primary, size: 26),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(estacion.nombre,
            style: const TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w700, fontSize: 14,
              color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(estacion.direccion,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: AppColors.textSecondary)),
          Text(estacion.ciudad,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
              color: AppColors.textHint)),
        ]),
      ),
    ]),
  );
}

class _MapaEstaciones extends StatelessWidget {
  final List<Estacion> estaciones;
  const _MapaEstaciones({required this.estaciones});

  @override
  Widget build(BuildContext context) {
    final validas = estaciones
        .where((e) => e.lat != 0 && e.lng != 0)
        .toList();
    final center = validas.isNotEmpty
        ? LatLng(validas.first.lat, validas.first.lng)
        : const LatLng(4.6097, -74.0817);

    return FlutterMap(
      options: MapOptions(initialCenter: center, initialZoom: 12),
      children: [
        TileLayer(
          urlTemplate        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.sosgo.app',
        ),
        MarkerLayer(
          markers: validas.map((e) => Marker(
            point : LatLng(e.lat, e.lng),
            width : 44, height: 44,
            child : Container(
              decoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle),
              child: const Icon(Icons.local_hospital,
                color: Colors.white, size: 22),
            ),
          )).toList(),
        ),
      ],
    );
  }
}
