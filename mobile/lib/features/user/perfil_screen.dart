import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../../core/models/historial_medico.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/api_service.dart';
import '../../core/services/paramedic_service.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  HistorialMedico?           _historial;
  List<ContactoEmergencia>   _contactos      = [];
  bool                       _loadingContactos = false;
  bool                       _subiendoFoto   = false;

  @override
  void initState() {
    super.initState();
    ParamedicService.getMiHistorial().then((h) {
      if (mounted) setState(() => _historial = h);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargarContactos());
  }

  // ── Cambiar foto de perfil ────────────────────────────────────────────────
  Future<void> _cambiarFoto() async {
    final fuente = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.camera_alt, color: AppColors.primary),
            title: const Text('Tomar foto',
              style: TextStyle(fontFamily: 'Poppins')),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library, color: AppColors.primary),
            title: const Text('Elegir de galería',
              style: TextStyle(fontFamily: 'Poppins')),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ]),
      ),
    );
    if (fuente == null) return;

    final picker = ImagePicker();
    final xFile  = await picker.pickImage(
        source: fuente, imageQuality: 75, maxWidth: 800);
    if (xFile == null || !mounted) return;

    setState(() => _subiendoFoto = true);
    // Extraemos las referencias antes del gap async
    final authProv  = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final form = FormData.fromMap({
        'foto': await MultipartFile.fromFile(xFile.path,
            filename: xFile.name),
      });
      final res = await ApiService.postForm(
          '${ApiConstants.baseUrl.replaceFirst('/api', '')}/api/perfil/foto',
          form);
      final fotoUrl = res.data['foto_url'] as String?;
      if (fotoUrl != null) {
        authProv.actualizarFoto(fotoUrl);
        messenger.showSnackBar(const SnackBar(
          content: Text('Foto actualizada',
            style: TextStyle(fontFamily: 'Poppins')),
          backgroundColor: AppColors.success));
      }
    } on DioException catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(ApiService.mensajeError(e),
          style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: AppColors.error));
    }
    if (mounted) setState(() => _subiendoFoto = false);
  }

  // ── Cargar contactos desde el backend ────────────────────────────────────
  Future<void> _cargarContactos() async {
    final userId = context.read<AuthProvider>().usuario?.id;
    if (userId == null) return;
    setState(() => _loadingContactos = true);
    try {
      final res  = await ApiService.get('${ApiConstants.baseUrl}/usuarios/$userId/contactos');
      final data = res.data is List
          ? res.data as List
          : (res.data['data'] as List? ?? []);
      setState(() {
        _contactos = data
            .map((e) => ContactoEmergencia.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } catch (_) {}
    setState(() => _loadingContactos = false);
  }

  // ── Agregar contacto ──────────────────────────────────────────────────────
  Future<void> _agregarContacto() async {
    final userId = context.read<AuthProvider>().usuario?.id;
    if (userId == null) return;

    final nombreCtrl   = TextEditingController();
    final telefonoCtrl = TextEditingController();
    final relacionCtrl = TextEditingController();
    final formKey      = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nuevo contacto',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre completo',
                border: OutlineInputBorder()),
              style: const TextStyle(fontFamily: 'Poppins'),
              validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: telefonoCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                border: OutlineInputBorder()),
              style: const TextStyle(fontFamily: 'Poppins'),
              validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: relacionCtrl,
              decoration: const InputDecoration(
                labelText: 'Relación (ej: mamá, hermano)',
                border: OutlineInputBorder()),
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: const Text('Guardar',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await ApiService.post('${ApiConstants.baseUrl}/contactos-emergencia', data: {
        'usuario_id'        : userId,
        'nombre_contacto'   : nombreCtrl.text.trim(),
        'telefono_contacto' : telefonoCtrl.text.trim(),
        'relacion_contacto' : relacionCtrl.text.trim().isNotEmpty
            ? relacionCtrl.text.trim() : 'Familiar',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Contacto agregado', style: TextStyle(fontFamily: 'Poppins')),
          backgroundColor: AppColors.success));
        _cargarContactos();
      }
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ApiService.mensajeError(e),
            style: const TextStyle(fontFamily: 'Poppins')),
          backgroundColor: AppColors.error));
      }
    }
  }

  // ── Eliminar contacto ─────────────────────────────────────────────────────
  Future<void> _eliminarContacto(ContactoEmergencia c) async {
    if (c.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar contacto'),
        content: Text('¿Eliminar a ${c.nombre}?'),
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
    if (ok != true) return;
    try {
      await ApiService.delete(
        '${ApiConstants.baseUrl}/contactos-emergencia/${c.id}');
      if (mounted) _cargarContactos();
    } catch (_) {}
  }

  Future<void> _llamar(String tel) async {
    final uri = Uri(scheme: 'tel', path: tel);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final usuario   = context.watch<AuthProvider>().usuario;
    final historial = _historial ?? HistorialMedico.empty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Cabecera ──────────────────────────────────────────────
          Container(
            padding   : const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color       : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow   : [
                BoxShadow(
                  color    : Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8),
              ],
            ),
            child: Row(children: [
              GestureDetector(
                onTap: _subiendoFoto ? null : _cambiarFoto,
                child: Stack(children: [
                  CircleAvatar(
                    radius         : 36,
                    backgroundColor: AppColors.divider,
                    backgroundImage: usuario?.fotoUrl != null
                        ? CachedNetworkImageProvider(
                            'http://localhost:8000${usuario!.fotoUrl!}')
                        : null,
                    child: usuario?.fotoUrl == null
                        ? Text(
                            (usuario?.nombre.isNotEmpty == true)
                                ? usuario!.nombre[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                              fontSize: 28, color: AppColors.primary))
                        : null,
                  ),
                  if (_subiendoFoto)
                    const Positioned.fill(child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 14))),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(usuario?.nombreCompleto ?? '---',
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                      fontSize: 17)),
                  Text(usuario?.email ?? '',
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontSize: 12,
                      color: AppColors.textSecondary)),
                  if (historial.edad != null)
                    Text('${historial.edad} años',
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 12,
                        color: AppColors.textSecondary)),
                ],
              )),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                child: Column(children: [
                  const Text('B',
                    style: TextStyle(
                      fontFamily: 'Poppins', color: Colors.white,
                      fontWeight: FontWeight.w900, fontSize: 18)),
                  Text(usuario?.tipoSangre ?? 'O+',
                    style: const TextStyle(
                      fontFamily: 'Poppins', color: Colors.white,
                      fontSize: 10, fontWeight: FontWeight.w600)),
                  const Text('Sangre',
                    style: TextStyle(
                      fontFamily: 'Poppins', color: Colors.white70, fontSize: 8)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          // ── Factores de riesgo ─────────────────────────────────────
          if (historial.factoresRiesgo.isNotEmpty) ...[
            const _SectionTitle(text: 'Factores de Riesgos'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: historial.factoresRiesgo.map((f) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color       : const Color(0xFFFFCDD2),
                  borderRadius: BorderRadius.circular(20)),
                child: Text(f.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                    fontSize: 12, color: AppColors.textPrimary)),
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // ── Datos personales ───────────────────────────────────────
          const _SectionTitle(text: 'Datos Personales'),
          const Divider(thickness: 1.5),
          const SizedBox(height: 4),
          _DataRow(label: 'Documento',  value: usuario?.numDoc ?? '---'),
          _DataRow(label: 'Teléfono',   value: usuario?.telefono ?? '---'),
          _DataRow(label: 'EPS',        value: historial.eps ?? '---'),
          _DataRow(label: 'Régimen',    value: historial.regimen ?? '---'),
          const Divider(thickness: 1.5),
          const SizedBox(height: 16),

          // ── Contactos de emergencia ────────────────────────────────
          Row(children: [
            const Expanded(child: _SectionTitle(text: 'CONTACTOS DE EMERGENCIA')),
            GestureDetector(
              onTap: _agregarContacto,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text('Agregar',
                    style: TextStyle(
                      fontFamily: 'Poppins', color: Colors.white,
                      fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 10),

          if (_loadingContactos)
            const Center(child: Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(strokeWidth: 2)))
          else if (_contactos.isEmpty)
            Container(
              padding   : const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color : AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider)),
              child: Row(children: [
                const Icon(Icons.person_add_alt_1,
                  color: AppColors.textHint, size: 24),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(usuario?.telefono ?? 'Sin contacto registrado',
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 14)),
                    const Text('Toca "Agregar" para añadir un contacto de emergencia',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontSize: 11,
                        color: AppColors.textSecondary)),
                  ],
                )),
                if (usuario?.telefono != null)
                  GestureDetector(
                    onTap: () => _llamar(usuario!.telefono),
                    child: Container(
                      width: 38, height: 38,
                      decoration: const BoxDecoration(
                        color: Color(0xFF43A047), shape: BoxShape.circle),
                      child: const Icon(Icons.phone, color: Colors.white, size: 20),
                    ),
                  ),
              ]),
            )
          else
            ..._contactos.map((c) => Container(
              margin    : const EdgeInsets.only(bottom: 8),
              padding   : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color       : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider)),
              child: Row(children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Text(
                    c.nombre.isNotEmpty ? c.nombre[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.nombre,
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 14)),
                    Text('${c.relacion} • ${c.telefono}',
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 12,
                        color: AppColors.textSecondary)),
                  ],
                )),
                GestureDetector(
                  onTap: () => _llamar(c.telefono),
                  child: Container(
                    width: 36, height: 36,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: const BoxDecoration(
                      color: Color(0xFF43A047), shape: BoxShape.circle),
                    child: const Icon(Icons.phone, color: Colors.white, size: 18))),
                GestureDetector(
                  onTap: () => _eliminarContacto(c),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline,
                      color: AppColors.error, size: 18))),
              ]),
            )),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) => Text(text,
    style: const TextStyle(
      fontFamily: 'Poppins', fontWeight: FontWeight.w700,
      fontSize: 15, color: AppColors.primary));
}

class _DataRow extends StatelessWidget {
  final String label;
  final String value;
  const _DataRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Text('$label: ',
        style: const TextStyle(
          fontFamily: 'Poppins', fontWeight: FontWeight.w700,
          fontSize: 14, color: AppColors.primary)),
      Expanded(child: Text(value,
        style: const TextStyle(
          fontFamily: 'Poppins', fontWeight: FontWeight.w600,
          fontSize: 14))),
    ]),
  );
}
