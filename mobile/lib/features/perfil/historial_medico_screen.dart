import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/historial_medico.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/historial_medico_service.dart';
import '../../widgets/custom_text_field.dart';

class HistorialMedicoScreen extends StatefulWidget {
  const HistorialMedicoScreen({super.key});

  @override
  State<HistorialMedicoScreen> createState() => _HistorialMedicoScreenState();
}

class _HistorialMedicoScreenState extends State<HistorialMedicoScreen> {
  List<HistorialMedico> _registros = [];
  bool    _loading = true;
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
      final data = await HistorialMedicoService.getPorUsuario(uid);
      setState(() { _registros = data; _loading = false; });
    } catch (e) {
      setState(() {
        _error   = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _agregar() async {
    final uid = context.read<AuthProvider>().usuario?.id;
    if (uid == null) return;
    final resultado = await showModalBottomSheet<HistorialMedico>(
      context           : context,
      isScrollControlled: true,
      backgroundColor   : Colors.transparent,
      builder           : (_) => _FormHistorialSheet(usuarioId: uid),
    );
    if (resultado != null) setState(() => _registros.add(resultado));
  }

  Future<void> _eliminar(HistorialMedico r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title  : const Text('Eliminar registro'),
        content: Text('¿Eliminar "${r.tipoLabel}: ${r.descripcion}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar',
              style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await HistorialMedicoService.eliminar(r.id);
      setState(() => _registros.removeWhere((x) => x.id == r.id));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Historial Médico',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _agregar),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargar),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : _registros.isEmpty
                  ? _buildVacio()
                  : RefreshIndicator(
                      onRefresh: _cargar,
                      child: ListView.separated(
                        padding        : const EdgeInsets.all(16),
                        itemCount      : _registros.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder    : (_, i) => _RegistroCard(
                          registro  : _registros[i],
                          onEliminar: () => _eliminar(_registros[i]),
                        ),
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed       : _agregar,
        backgroundColor : AppColors.primary,
        foregroundColor : Colors.white,
        child           : const Icon(Icons.add),
      ),
    );
  }

  Widget _buildVacio() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.medical_information_outlined,
        size: 64, color: AppColors.textHint),
      const SizedBox(height: 16),
      const Text('Sin registros médicos',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
          fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      const Text('Agrega alergias, condiciones y medicamentos',
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
          color: AppColors.textHint)),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        onPressed: _agregar,
        icon : const Icon(Icons.add),
        label: const Text('Agregar registro'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white),
      ),
    ]),
  );

  Widget _buildError() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.wifi_off_rounded, size: 52, color: AppColors.textHint),
      const SizedBox(height: 12),
      const Text('No se pudo cargar el historial',
        style: TextStyle(fontFamily: 'Poppins',
          color: AppColors.textSecondary, fontSize: 14)),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: _cargar, child: const Text('Reintentar')),
    ]),
  );
}

class _RegistroCard extends StatelessWidget {
  final HistorialMedico registro;
  final VoidCallback    onEliminar;
  const _RegistroCard({required this.registro, required this.onEliminar});

  Color get _color {
    switch (registro.tipo) {
      case 'alergia'    : return AppColors.error;
      case 'condicion'  : return AppColors.warning;
      case 'medicamento': return AppColors.secondary;
      case 'cirugia'    : return AppColors.primary;
      default           : return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding   : const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border      : Border(left: BorderSide(color: _color, width: 4)),
      boxShadow   : const [BoxShadow(color: Color(0x0A000000),
        blurRadius: 6, offset: Offset(0, 2))],
    ),
    child: Row(children: [
      Text(registro.emoji, style: const TextStyle(fontSize: 28)),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding   : const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color       : _color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(registro.tipoLabel,
                style: TextStyle(fontFamily: 'Poppins', fontSize: 11,
                  fontWeight: FontWeight.w700, color: _color)),
            ),
            if (!registro.activo) ...[
              const SizedBox(width: 6),
              Container(
                padding   : const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color       : AppColors.textHint.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('Inactivo',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                    color: AppColors.textHint)),
              ),
            ],
          ]),
          const SizedBox(height: 6),
          Text(registro.descripcion,
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
              color: AppColors.textPrimary)),
          if (registro.fechaInicio != null) ...[
            const SizedBox(height: 4),
            Text('Desde: ${registro.fechaInicio}',
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                color: AppColors.textSecondary)),
          ],
        ]),
      ),
      IconButton(
        icon     : const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
        onPressed: onEliminar,
        padding  : EdgeInsets.zero,
      ),
    ]),
  );
}

// ── Formulario agregar registro ───────────────────────────────────────────
class _FormHistorialSheet extends StatefulWidget {
  final int usuarioId;
  const _FormHistorialSheet({required this.usuarioId});

  @override
  State<_FormHistorialSheet> createState() => _FormHistorialSheetState();
}

class _FormHistorialSheetState extends State<_FormHistorialSheet> {
  final _formKey   = GlobalKey<FormState>();
  final _descCtrl  = TextEditingController();
  String _tipo     = 'alergia';
  bool   _loading  = false;

  @override
  void dispose() { _descCtrl.dispose(); super.dispose(); }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final reg = await HistorialMedicoService.crear(
        usuarioId  : widget.usuarioId,
        tipo       : _tipo,
        descripcion: _descCtrl.text.trim(),
      );
      if (mounted) Navigator.pop(context, reg);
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
    child: Form(
      key: _formKey,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4,
          decoration: BoxDecoration(color: AppColors.divider,
            borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        const Text('Agregar registro médico',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 17,
            fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 20),

        DropdownButtonFormField<String>(
          value    : _tipo,
          items    : HistorialMedico.tipos.map((t) => DropdownMenuItem(
            value: t,
            child: Text(HistorialMedico(
              id: 0, tipo: t, descripcion: '').tipoLabel),
          )).toList(),
          onChanged: (v) => setState(() => _tipo = v!),
          decoration: InputDecoration(
            labelText : 'Tipo',
            prefixIcon: const Icon(Icons.category_outlined,
              color: AppColors.primary),
            border    : OutlineInputBorder(
              borderRadius: BorderRadius.circular(12)),
            filled    : true, fillColor: AppColors.surface,
          ),
        ),
        const SizedBox(height: 14),

        CustomTextField(
          controller: _descCtrl,
          label     : 'Descripción',
          icon      : Icons.description_outlined,
          maxLines  : 2,
          validator : (v) => (v == null || v.isEmpty)
              ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 24),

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
    ),
  );
}
