import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/cobertura_salud.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/cobertura_salud_service.dart';
import '../../widgets/custom_text_field.dart';

class CoberturaSaludScreen extends StatefulWidget {
  const CoberturaSaludScreen({super.key});

  @override
  State<CoberturaSaludScreen> createState() => _CoberturaSaludScreenState();
}

class _CoberturaSaludScreenState extends State<CoberturaSaludScreen> {
  CoberturaSalud? _cobertura;
  bool    _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final uid = context.read<AuthProvider>().usuario?.id;
    if (uid == null) return;
    setState(() => _loading = true);
    final data = await CoberturaSaludService.getPorUsuario(uid);
    setState(() { _cobertura = data; _loading = false; });
  }

  Future<void> _editar() async {
    final uid = context.read<AuthProvider>().usuario?.id;
    if (uid == null) return;
    final resultado = await showModalBottomSheet<CoberturaSalud>(
      context           : context,
      isScrollControlled: true,
      backgroundColor   : Colors.transparent,
      builder           : (_) => _FormCoberturaSheet(
        usuarioId: uid,
        actual   : _cobertura,
      ),
    );
    if (resultado != null) setState(() => _cobertura = resultado);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cobertura de Salud',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: _editar),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _cobertura == null
              ? _buildVacio()
              : _buildContenido(),
      floatingActionButton: _cobertura == null
          ? FloatingActionButton.extended(
              onPressed       : _editar,
              backgroundColor : AppColors.primary,
              foregroundColor : Colors.white,
              icon            : const Icon(Icons.add),
              label           : const Text('Agregar cobertura',
                style: TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }

  Widget _buildVacio() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.health_and_safety_outlined,
        size: 64, color: AppColors.textHint),
      const SizedBox(height: 16),
      const Text('Sin cobertura registrada',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
          fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      const Text('Agrega tu EPS, ARL y más',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
          color: AppColors.textHint)),
    ]),
  );

  Widget _buildContenido() {
    final c = _cobertura!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        _InfoCard(titulo: 'Seguro médico', items: [
          if (c.eps != null)     _Item(Icons.local_hospital_outlined, 'EPS', c.eps!),
          if (c.arl != null)     _Item(Icons.work_outline, 'ARL', c.arl!),
          if (c.regimen != null) _Item(Icons.assignment_outlined, 'Régimen', c.regimen!),
        ]),
        const SizedBox(height: 14),
        _InfoCard(titulo: 'Información adicional', items: [
          _Item(
            c.soatVigente ? Icons.check_circle_outline : Icons.cancel_outlined,
            'SOAT vigente',
            c.soatVigente ? 'Sí' : 'No',
            color: c.soatVigente ? AppColors.success : AppColors.textSecondary,
          ),
          _Item(
            c.donanteOrganos ? Icons.favorite_outline : Icons.favorite_border,
            'Donante de órganos',
            c.donanteOrganos ? 'Sí' : 'No',
            color: c.donanteOrganos ? AppColors.error : AppColors.textSecondary,
          ),
        ]),
        if (c.fechaInicio != null || c.fechaFin != null) ...[
          const SizedBox(height: 14),
          _InfoCard(titulo: 'Vigencia', items: [
            if (c.fechaInicio != null)
              _Item(Icons.calendar_today_outlined, 'Inicio', c.fechaInicio!),
            if (c.fechaFin != null)
              _Item(Icons.event_outlined, 'Fin', c.fechaFin!),
          ]),
        ],
      ]),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String    titulo;
  final List<_Item> items;
  const _InfoCard({required this.titulo, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color       : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow   : const [BoxShadow(color: Color(0x0A000000),
          blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Text(titulo,
            style: const TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w700, fontSize: 13,
              color: AppColors.primary)),
        ),
        const Divider(height: 1),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Icon(item.icono, size: 20,
              color: item.color ?? AppColors.primary),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.etiqueta,
                style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.textSecondary)),
              Text(item.valor,
                style: TextStyle(fontFamily: 'Poppins',
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: item.color ?? AppColors.textPrimary)),
            ]),
          ]),
        )),
      ]),
    );
  }
}

class _Item {
  final IconData icono;
  final String   etiqueta;
  final String   valor;
  final Color?   color;
  const _Item(this.icono, this.etiqueta, this.valor, {this.color});
}

// ── Formulario de cobertura ───────────────────────────────────────────────
class _FormCoberturaSheet extends StatefulWidget {
  final int            usuarioId;
  final CoberturaSalud? actual;
  const _FormCoberturaSheet({required this.usuarioId, this.actual});

  @override
  State<_FormCoberturaSheet> createState() => _FormCoberturaSheetState();
}

class _FormCoberturaSheetState extends State<_FormCoberturaSheet> {
  final _epsCtrl = TextEditingController();
  final _arlCtrl = TextEditingController();
  String? _regimen;
  bool    _soat           = false;
  bool    _donanteOrganos = false;
  bool    _loading        = false;

  @override
  void initState() {
    super.initState();
    final c = widget.actual;
    if (c != null) {
      _epsCtrl.text     = c.eps ?? '';
      _arlCtrl.text     = c.arl ?? '';
      _regimen          = c.regimen;
      _soat             = c.soatVigente;
      _donanteOrganos   = c.donanteOrganos;
    }
  }

  @override
  void dispose() {
    _epsCtrl.dispose();
    _arlCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _loading = true);
    try {
      final cob = await CoberturaSaludService.guardar(
        usuarioId     : widget.usuarioId,
        eps           : _epsCtrl.text.trim().isEmpty ? null : _epsCtrl.text.trim(),
        arl           : _arlCtrl.text.trim().isEmpty ? null : _arlCtrl.text.trim(),
        regimen       : _regimen,
        soatVigente   : _soat,
        donanteOrganos: _donanteOrganos,
      );
      if (mounted) Navigator.pop(context, cob);
    } catch (_) {
      setState(() => _loading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar'),
          backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(20, 16, 20,
      20 + MediaQuery.of(context).viewInsets.bottom),
    decoration: const BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 40, height: 4,
        decoration: BoxDecoration(color: AppColors.divider,
          borderRadius: BorderRadius.circular(2))),
      const SizedBox(height: 20),
      const Text('Cobertura de salud',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 17,
          fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      const SizedBox(height: 20),

      CustomTextField(
        controller: _epsCtrl,
        label     : 'EPS',
        icon      : Icons.local_hospital_outlined,
      ),
      const SizedBox(height: 12),
      CustomTextField(
        controller: _arlCtrl,
        label     : 'ARL',
        icon      : Icons.work_outline,
      ),
      const SizedBox(height: 12),

      DropdownButtonFormField<String>(
        value   : _regimen,
        items   : [
          const DropdownMenuItem(value: null, child: Text('Sin régimen')),
          ...CoberturaSalud.regimenes.map((r) =>
            DropdownMenuItem(value: r, child: Text(r))),
        ],
        onChanged: (v) => setState(() => _regimen = v),
        decoration: InputDecoration(
          labelText : 'Régimen',
          prefixIcon: const Icon(Icons.assignment_outlined,
            color: AppColors.primary),
          border    : OutlineInputBorder(
            borderRadius: BorderRadius.circular(12)),
          filled    : true, fillColor: AppColors.surface,
        ),
      ),
      const SizedBox(height: 8),

      SwitchListTile(
        value    : _soat,
        onChanged: (v) => setState(() => _soat = v),
        title    : const Text('SOAT vigente',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14)),
        activeColor: AppColors.primary,
        contentPadding: EdgeInsets.zero,
      ),
      SwitchListTile(
        value    : _donanteOrganos,
        onChanged: (v) => setState(() => _donanteOrganos = v),
        title    : const Text('Donante de órganos',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14)),
        activeColor: AppColors.primary,
        contentPadding: EdgeInsets.zero,
      ),
      const SizedBox(height: 16),

      SizedBox(
        width: double.infinity, height: 50,
        child: ElevatedButton(
          onPressed: _loading ? null : _guardar,
          style    : ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14))),
          child: _loading
              ? const SizedBox(width: 22, height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5))
              : const Text('Guardar',
                  style: TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600, fontSize: 16)),
        ),
      ),
    ]),
  );
}
