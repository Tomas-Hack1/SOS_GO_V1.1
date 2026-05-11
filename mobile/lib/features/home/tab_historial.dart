import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/solicitud.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/solicitud_service.dart';

class TabHistorial extends StatefulWidget {
  const TabHistorial({super.key});

  @override
  State<TabHistorial> createState() => _TabHistorialState();
}

class _TabHistorialState extends State<TabHistorial> {
  List<Solicitud> _solicitudes = [];
  bool   _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final uid = context.read<AuthProvider>().usuario?.id;
    if (uid == null) return;
    setState(() { _loading = true; _error = null; });
    try {
      final data = await SolicitudService.getMisSolicitudes(uid);
      setState(() { _solicitudes = data; _loading = false; });
    } catch (e) {
      setState(() {
        _error   = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mis Solicitudes',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargar),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : _solicitudes.isEmpty
                  ? _buildVacio()
                  : RefreshIndicator(
                      onRefresh: _cargar,
                      child: ListView.separated(
                        padding    : const EdgeInsets.all(16),
                        itemCount  : _solicitudes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) =>
                            _SolicitudCard(solicitud: _solicitudes[i]),
                      ),
                    ),
    );
  }

  Widget _buildVacio() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.history, size: 64, color: AppColors.textHint),
      const SizedBox(height: 16),
      const Text('Sin solicitudes aún',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
          fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      const Text('Tus emergencias solicitadas aparecerán aquí',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
          color: AppColors.textHint)),
    ]),
  );

  Widget _buildError() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.textHint),
      const SizedBox(height: 16),
      const Text('Sin historial disponible',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
          fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      const Text('No se pudo cargar el historial.\nVerifica tu conexión.',
        textAlign: TextAlign.center,
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
          color: AppColors.textHint)),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        onPressed: _cargar,
        icon : const Icon(Icons.refresh),
        label: const Text('Reintentar',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ]),
  );
}

class _SolicitudCard extends StatelessWidget {
  final Solicitud solicitud;
  const _SolicitudCard({required this.solicitud});

  @override
  Widget build(BuildContext context) {
    final color  = _colorEstado(solicitud.estadoActual);
    final fecha  = DateFormat('dd/MM/yyyy HH:mm').format(solicitud.fechaHora);
    final tipo   = solicitud.tipoEmergencia?['nombre'] as String? ?? 'Emergencia';
    final ambul  = solicitud.ambulancia?['placa'] as String?;

    return Container(
      padding   : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color       : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border      : Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow   : const [BoxShadow(color: Color(0x0A000000),
          blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(tipo,
              style: const TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w700, fontSize: 15,
                color: AppColors.textPrimary)),
          ),
          _ChipEstado(estado: solicitud.estadoActual, color: color),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.calendar_today_outlined, size: 14,
            color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(fecha,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: AppColors.textSecondary)),
        ]),
        if (ambul != null) ...[
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.local_hospital_outlined, size: 14,
              color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text('Ambulancia: $ambul',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                color: AppColors.textSecondary)),
          ]),
        ],
        if (solicitud.notas != null && solicitud.notas!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(solicitud.notas!,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: AppColors.textSecondary),
            maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ]),
    );
  }

  Color _colorEstado(String estado) {
    return AppColors.estadoColors[estado] ?? AppColors.textSecondary;
  }
}

class _ChipEstado extends StatelessWidget {
  final String estado;
  final Color  color;
  const _ChipEstado({required this.estado, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding   : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color       : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(estado.replaceAll('_', ' '),
        style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
          fontWeight: FontWeight.w600, color: color)),
    );
  }
}
