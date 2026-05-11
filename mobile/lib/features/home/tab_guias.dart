import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/guia_ap.dart';
import '../../core/models/tipo_emergencia.dart';
import '../../core/services/guia_ap_service.dart';
import '../../core/services/solicitud_service.dart';

class TabGuias extends StatefulWidget {
  const TabGuias({super.key});

  @override
  State<TabGuias> createState() => _TabGuiasState();
}

class _TabGuiasState extends State<TabGuias> {
  List<TipoEmergencia> _tipos   = [];
  bool    _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await SolicitudService.getTiposEmergencia();
      setState(() { _tipos = data; _loading = false; });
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
        title: const Text('Guías de Atención Prehospitalaria',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor          : AppColors.primary,
        foregroundColor          : Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargar),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? _buildError()
              : _tipos.isEmpty
                  ? _buildVacio()
                  : RefreshIndicator(
                      onRefresh: _cargar,
                      child: ListView.separated(
                        padding        : const EdgeInsets.all(16),
                        itemCount      : _tipos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder    : (_, i) => _TipoCard(tipo: _tipos[i]),
                      ),
                    ),
    );
  }

  Widget _buildError() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.textHint),
        const SizedBox(height: 16),
        const Text('No se pudieron cargar las guías',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
            fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Text(_error!,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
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
    ),
  );

  Widget _buildVacio() => const Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.menu_book_outlined, size: 64, color: AppColors.textHint),
      SizedBox(height: 16),
      Text('Sin guías disponibles',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
          fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
    ]),
  );
}

class _TipoCard extends StatelessWidget {
  final TipoEmergencia tipo;
  const _TipoCard({required this.tipo});

  Color get _color => tipo.prioridad == 1
      ? AppColors.error
      : tipo.prioridad == 2 ? AppColors.warning : AppColors.success;

  @override
  Widget build(BuildContext context) {
    return Material(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      elevation   : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => _PasosScreen(tipo: tipo))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width : 52, height: 52,
              decoration: BoxDecoration(
                color       : _color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(tipo.emoji,
                style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tipo.nombre,
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700, fontSize: 15,
                    color: AppColors.textPrimary)),
                if (tipo.descripcion != null && tipo.descripcion!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(tipo.descripcion!,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                      color: AppColors.textSecondary),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ]),
            ),
            const SizedBox(width: 8),
            Column(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color       : _color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('P${tipo.prioridad}',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                    fontWeight: FontWeight.w700, color: _color)),
              ),
              const SizedBox(height: 6),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ── Pantalla de pasos ─────────────────────────────────────────────────────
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
    final color = widget.tipo.prioridad == 1
        ? AppColors.error
        : widget.tipo.prioridad == 2 ? AppColors.warning : AppColors.success;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${widget.tipo.emoji} ${widget.tipo.nombre}',
          style: const TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w600, fontSize: 16)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargar),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_rounded, size: 48,
                      color: AppColors.textHint),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _cargar,
                      child: const Text('Reintentar')),
                  ]))
              : _pasos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.menu_book_outlined, size: 64,
                            color: color.withValues(alpha: 0.4)),
                          const SizedBox(height: 16),
                          const Text('Sin guías para este tipo',
                            style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 15, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          const Text('Llama al 123 en caso de emergencia',
                            style: TextStyle(fontFamily: 'Poppins',
                              fontSize: 13, color: AppColors.textHint)),
                        ],
                      ))
                  : ListView.separated(
                      padding        : const EdgeInsets.all(16),
                      itemCount      : _pasos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder    : (_, i) => _PasoCard(
                        paso : _pasos[i],
                        color: color,
                      ),
                    ),
    );
  }
}

class _PasoCard extends StatelessWidget {
  final GuiaAp paso;
  final Color  color;
  const _PasoCard({required this.paso, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding   : const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      boxShadow   : const [BoxShadow(color: Color(0x0A000000),
        blurRadius: 6, offset: Offset(0, 2))],
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width : 40, height: 40,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Center(
          child: Text('${paso.paso}',
            style: const TextStyle(fontFamily: 'Poppins',
              color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Text(paso.instruccion,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
            color: AppColors.textPrimary, height: 1.6)),
      ),
    ]),
  );
}
