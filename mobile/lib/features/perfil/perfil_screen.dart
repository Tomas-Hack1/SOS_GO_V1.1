import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/contacto_emergencia.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/contacto_service.dart';
import '../../widgets/custom_text_field.dart';
import 'historial_medico_screen.dart';
import 'cobertura_salud_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  List<ContactoEmergencia> _contactos = [];
  bool _cargandoContactos = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargarContactos());
  }

  Future<void> _cargarContactos() async {
    final uid = context.read<AuthProvider>().usuario?.id;
    if (uid == null) return;
    setState(() => _cargandoContactos = true);
    try {
      final data = await ContactoService.getPorUsuario(uid);
      setState(() { _contactos = data; _cargandoContactos = false; });
    } catch (_) {
      setState(() => _cargandoContactos = false);
    }
  }

  Future<void> _agregarContacto() async {
    final uid = context.read<AuthProvider>().usuario?.id;
    if (uid == null) return;

    final resultado = await showModalBottomSheet<ContactoEmergencia>(
      context           : context,
      isScrollControlled: true,
      backgroundColor   : Colors.transparent,
      builder           : (_) => _FormContactoSheet(usuarioId: uid),
    );

    if (resultado != null) {
      setState(() => _contactos.add(resultado));
    }
  }

  Future<void> _eliminarContacto(ContactoEmergencia c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title  : const Text('Eliminar contacto'),
        content: Text('¿Eliminar a ${c.nombre}?'),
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
      await ContactoService.eliminar(c.id);
      setState(() => _contactos.removeWhere((x) => x.id == c.id));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar el contacto')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mi Perfil',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        backgroundColor          : AppColors.primary,
        foregroundColor          : Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: usuario == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar
                  FadeInDown(
                    child: Container(
                      width: 90, height: 90,
                      decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.person,
                        color: Colors.white, size: 52),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeInDown(delay: const Duration(milliseconds: 100), child:
                    Text(usuario.nombreCompleto,
                      style: const TextStyle(fontFamily: 'Poppins',
                        fontSize: 20, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary))),
                  Text('@${usuario.username}',
                    style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 28),

                  // Datos personales
                  FadeInUp(delay: const Duration(milliseconds: 150), child:
                    _Seccion(
                      titulo: 'Datos personales',
                      items : [
                        _Item(Icons.email_outlined,     'Correo',       usuario.email),
                        _Item(Icons.phone_outlined,     'Teléfono',     usuario.telefono),
                        _Item(Icons.badge_outlined,     usuario.tipoDoc, usuario.numDoc),
                        _Item(Icons.bloodtype_outlined, 'Tipo de sangre', usuario.tipoSangre),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Contactos de emergencia
                  FadeInUp(delay: const Duration(milliseconds: 200), child:
                    _ContactosSeccion(
                      contactos       : _contactos,
                      cargando        : _cargandoContactos,
                      onAgregar       : _agregarContacto,
                      onEliminar      : _eliminarContacto,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Accesos rápidos a otras secciones
                  FadeInUp(delay: const Duration(milliseconds: 250), child:
                    Column(children: [
                      _AccesoRapido(
                        icono   : Icons.medical_information_outlined,
                        titulo  : 'Historial médico',
                        subtitulo: 'Alergias, condiciones y medicamentos',
                        onTap   : () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) =>
                            const HistorialMedicoScreen())),
                      ),
                      const SizedBox(height: 10),
                      _AccesoRapido(
                        icono   : Icons.health_and_safety_outlined,
                        titulo  : 'Cobertura de salud',
                        subtitulo: 'EPS, ARL, régimen y SOAT',
                        onTap   : () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) =>
                            const CoberturaSaludScreen())),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
    );
  }
}

// ── Sección contactos ──────────────────────────────────────────────────────
class _ContactosSeccion extends StatelessWidget {
  final List<ContactoEmergencia> contactos;
  final bool                     cargando;
  final VoidCallback             onAgregar;
  final void Function(ContactoEmergencia) onEliminar;

  const _ContactosSeccion({
    required this.contactos,
    required this.cargando,
    required this.onAgregar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color       : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow   : const [BoxShadow(color: Color(0x0A000000),
          blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Row(children: [
            const Expanded(
              child: Text('Contactos de emergencia',
                style: TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700, fontSize: 14,
                  color: AppColors.primary)),
            ),
            IconButton(
              icon     : const Icon(Icons.add_circle_outline,
                color: AppColors.primary),
              tooltip  : 'Agregar contacto',
              onPressed: onAgregar,
            ),
          ]),
        ),
        const Divider(height: 1),
        if (cargando)
          const Padding(
            padding: EdgeInsets.all(16),
            child  : Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (contactos.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child  : Row(children: [
              Icon(Icons.info_outline, size: 16, color: AppColors.textHint),
              SizedBox(width: 8),
              Text('Sin contactos registrados',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.textHint)),
            ]),
          )
        else
          ...contactos.map((c) => _ContactoTile(
            contacto : c,
            onEliminar: () => onEliminar(c),
          )),
      ]),
    );
  }
}

class _ContactoTile extends StatelessWidget {
  final ContactoEmergencia contacto;
  final VoidCallback       onEliminar;
  const _ContactoTile({required this.contacto, required this.onEliminar});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(children: [
      const Icon(Icons.person_outline, color: AppColors.primary, size: 22),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(contacto.nombre,
            style: const TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w600, fontSize: 14,
              color: AppColors.textPrimary)),
          Text('${contacto.relacion} · ${contacto.telefono}',
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: AppColors.textSecondary)),
        ]),
      ),
      IconButton(
        icon     : const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
        onPressed: onEliminar,
        tooltip  : 'Eliminar',
        padding  : EdgeInsets.zero,
      ),
    ]),
  );
}

// ── Formulario agregar contacto ────────────────────────────────────────────
class _FormContactoSheet extends StatefulWidget {
  final int usuarioId;
  const _FormContactoSheet({required this.usuarioId});

  @override
  State<_FormContactoSheet> createState() => _FormContactoSheetState();
}

class _FormContactoSheetState extends State<_FormContactoSheet> {
  final _formKey    = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _telCtrl    = TextEditingController();
  final _relCtrl    = TextEditingController();
  bool  _loading    = false;

  final _relaciones = ['Esposo/a', 'Padre/Madre', 'Hijo/a', 'Hermano/a',
    'Amigo/a', 'Médico', 'Otro'];
  String _relacion = 'Esposo/a';

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telCtrl.dispose();
    _relCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final contacto = await ContactoService.crear(
        usuarioId  : widget.usuarioId,
        nombre     : _nombreCtrl.text.trim(),
        telefono   : _telCtrl.text.trim(),
        relacion   : _relacion,
      );
      if (mounted) Navigator.pop(context, contacto);
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error,
          ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
          const Text('Agregar contacto de emergencia',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 17,
              fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 20),

          CustomTextField(
            controller: _nombreCtrl,
            label     : 'Nombre completo',
            icon      : Icons.person_outline,
            validator : (v) => (v == null || v.isEmpty) ? 'Campo requerido' : null,
          ),
          const SizedBox(height: 14),

          CustomTextField(
            controller  : _telCtrl,
            label       : 'Teléfono',
            icon        : Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator   : (v) => (v == null || v.length < 7)
                ? 'Teléfono inválido' : null,
          ),
          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            initialValue: _relacion,
            items     : _relaciones.map((r) =>
              DropdownMenuItem(value: r, child: Text(r))).toList(),
            onChanged : (v) => setState(() => _relacion = v!),
            decoration: InputDecoration(
              labelText     : 'Relación',
              prefixIcon    : const Icon(Icons.people_outline,
                color: AppColors.primary),
              border        : OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
              filled        : true,
              fillColor     : AppColors.surface,
            ),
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
}

// ── Widget reutilizable ───────────────────────────────────────────────────
class _Seccion extends StatelessWidget {
  final String      titulo;
  final List<_Item> items;
  const _Seccion({required this.titulo, required this.items});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color       : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow   : const [BoxShadow(color: Color(0x0A000000),
        blurRadius: 8, offset: Offset(0, 2))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(titulo,
          style: const TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w700, fontSize: 14,
            color: AppColors.primary)),
      ),
      const Divider(height: 1),
      ...items.map((item) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(children: [
          Icon(item.icono, color: AppColors.primary, size: 20),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.etiqueta,
              style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 11, color: AppColors.textSecondary)),
            Text(item.valor,
              style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 14, fontWeight: FontWeight.w500,
                color: AppColors.textPrimary)),
          ]),
        ]),
      )),
    ]),
  );
}

class _Item {
  final IconData icono;
  final String   etiqueta;
  final String   valor;
  const _Item(this.icono, this.etiqueta, this.valor);
}

class _AccesoRapido extends StatelessWidget {
  final IconData     icono;
  final String       titulo;
  final String       subtitulo;
  final VoidCallback onTap;

  const _AccesoRapido({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color       : AppColors.surface,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap       : onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width : 44, height: 44,
            decoration: BoxDecoration(
              color       : AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600, fontSize: 14,
                    color: AppColors.textPrimary)),
                Text(subtitulo,
                  style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: AppColors.textSecondary)),
              ]),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ]),
      ),
    ),
  );
}
