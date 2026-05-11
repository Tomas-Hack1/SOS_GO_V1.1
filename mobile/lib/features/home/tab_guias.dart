import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/guia_ap.dart';
import '../../core/models/tipo_emergencia.dart';
import '../../core/providers/solicitud_provider.dart';
import '../../core/services/guia_ap_service.dart';

class TabGuias extends StatelessWidget {
  const TabGuias({super.key});

  @override
  Widget build(BuildContext context) {
    final prov  = context.watch<SolicitudProvider>();
    final tipos = prov.tipos;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Guías de Atención',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor          : AppColors.primary,
        foregroundColor          : Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: prov.cargandoTipos
          ? const Center(child: CircularProgressIndicator())
          : tipos.isEmpty
              ? _buildVacio(context, prov)
              : ListView.separated(
                  padding        : const EdgeInsets.all(16),
                  itemCount      : tipos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder    : (_, i) => _TipoCard(tipo: tipos[i]),
                ),
    );
  }

  Widget _buildVacio(BuildContext context, SolicitudProvider prov) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.menu_book_outlined, size: 64, color: AppColors.textHint),
      const SizedBox(height: 16),
      const Text('No se pudieron cargar las guías',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
          fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      const Text('Verifica tu conexión e intenta de nuevo',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
          color: AppColors.textHint)),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        onPressed: prov.cargarTiposEmergencia,
        icon : const Icon(Icons.refresh),
        label: const Text('Reintentar'),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary,
          foregroundColor: Colors.white),
      ),
    ]),
  );
}

class _TipoCard extends StatelessWidget {
  final TipoEmergencia tipo;
  const _TipoCard({required this.tipo});

  @override
  Widget build(BuildContext context) {
    final color = tipo.prioridad == 1
        ? AppColors.error
        : tipo.prioridad == 2
            ? AppColors.warning
            : AppColors.success;

    return Material(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      elevation   : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => _PasosScreen(tipo: tipo))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width : 48, height: 48,
              decoration: BoxDecoration(
                color       : color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(tipo.emoji,
                style: const TextStyle(fontSize: 24))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tipo.nombre,
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700, fontSize: 15,
                    color: AppColors.textPrimary)),
                if (tipo.descripcion != null)
                  Text(tipo.descripcion!,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                      color: AppColors.textSecondary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ]),
        ),
      ),
    );
  }
}

// ── Pantalla de pasos por tipo de emergencia ──────────────────────────────
class _PasosScreen extends StatefulWidget {
  final TipoEmergencia tipo;
  const _PasosScreen({required this.tipo});

  @override
  State<_PasosScreen> createState() => _PasosScreenState();
}

class _PasosScreenState extends State<_PasosScreen> {
  List<GuiaAp> _pasos   = [];
  bool         _loading = true;
  String?      _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() { _loading = true; _error = null; });
    try {
      _pasos = await GuiaApService.getPorTipoEmergencia(widget.tipo.id);
      setState(() => _loading = false);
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
        title: Text('${widget.tipo.emoji} ${widget.tipo.nombre}',
          style: const TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _cargar,
                      child: const Text('Reintentar')),
                  ]))
              : _pasos.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline, size: 48,
                            color: AppColors.textHint),
                          SizedBox(height: 12),
                          Text('Sin guías registradas para este tipo',
                            style: TextStyle(fontFamily: 'Poppins',
                              color: AppColors.textSecondary)),
                        ],
                      ))
                  : ListView.separated(
                      padding        : const EdgeInsets.all(16),
                      itemCount      : _pasos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder    : (_, i) => _PasoCard(paso: _pasos[i]),
                    ),
    );
  }
}

class _PasoCard extends StatelessWidget {
  final GuiaAp paso;
  const _PasoCard({required this.paso});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding   : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color       : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow   : const [BoxShadow(color: Color(0x0A000000),
          blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width : 36, height: 36,
          decoration: const BoxDecoration(
            color: AppColors.primary, shape: BoxShape.circle),
          child: Center(
            child: Text('${paso.paso}',
              style: const TextStyle(fontFamily: 'Poppins',
                color: Colors.white, fontWeight: FontWeight.w700,
                fontSize: 15)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(paso.instruccion,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
              color: AppColors.textPrimary, height: 1.5)),
        ),
      ]),
    );
  }
}
