import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/cobertura_salud_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/sos_loading_button.dart';
import '../home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nombreCtrl  = TextEditingController();
  final _apellCtrl   = TextEditingController();
  final _userCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _docCtrl     = TextEditingController();
  final _telCtrl     = TextEditingController();
  final _epsCtrl     = TextEditingController();
  final _arlCtrl     = TextEditingController();

  String _tipoDoc    = 'CC';
  String _tipoSangre = 'O+';
  String _regimen    = 'contributivo';
  bool   _obscure    = true;
  bool   _saltarSalud = false;
  int    _step       = 0;

  final _tiposDoc    = ['CC', 'TI', 'CE', 'PA'];
  final _tiposSangre = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final _regimenes   = ['contributivo', 'subsidiado', 'especial', 'excepcion'];

  @override
  void dispose() {
    for (final c in [_nombreCtrl, _apellCtrl, _userCtrl, _emailCtrl,
                     _passCtrl, _docCtrl, _telCtrl, _epsCtrl, _arlCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ok   = await auth.register(
      nombre    : _nombreCtrl.text.trim(),
      apellidos : _apellCtrl.text.trim(),
      username  : _userCtrl.text.trim(),
      email     : _emailCtrl.text.trim(),
      password  : _passCtrl.text,
      tipoDoc   : _tipoDoc,
      numDoc    : _docCtrl.text.trim(),
      telefono  : _telCtrl.text.trim(),
      tipoSangre: _tipoSangre,
    );

    if (!mounted) return;

    if (!ok) {
      if (auth.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.error!), backgroundColor: AppColors.error));
        auth.clearError();
      }
      return;
    }

    // Paso 3: guardar cobertura salud si el usuario no omitió
    if (!_saltarSalud) {
      final uid = auth.usuario?.id;
      if (uid != null) {
        final eps     = _epsCtrl.text.trim();
        final arl     = _arlCtrl.text.trim();
        try {
          await CoberturaSaludService.guardar(
            usuarioId: uid,
            eps    : eps.isNotEmpty ? eps : null,
            arl    : arl.isNotEmpty ? arl : null,
            regimen: _regimen,
          );
        } catch (_) {
          // No crítico — el usuario puede completarlo desde el perfil
        }
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  // ── Paso 0: Datos personales ────────────────────────────────────────────
  Widget _buildStep0() => Column(children: [
    _field(_nombreCtrl, 'Nombre', Icons.person_outline,
      validator: (v) => (v == null || v.isEmpty) ? 'Campo requerido' : null),
    const SizedBox(height: 14),
    _field(_apellCtrl, 'Apellidos', Icons.person_outline,
      validator: (v) => (v == null || v.isEmpty) ? 'Campo requerido' : null),
    const SizedBox(height: 14),
    _field(_telCtrl, 'Teléfono', Icons.phone_outlined,
      keyboard: TextInputType.phone,
      validator: (v) => (v == null || v.length < 7) ? 'Teléfono inválido' : null),
    const SizedBox(height: 14),
    _dropdown('Tipo de documento', _tiposDoc, _tipoDoc,
      (v) => setState(() => _tipoDoc = v!)),
    const SizedBox(height: 14),
    _field(_docCtrl, 'Número de documento', Icons.badge_outlined,
      keyboard: TextInputType.number,
      validator: (v) => (v == null || v.isEmpty) ? 'Campo requerido' : null),
    const SizedBox(height: 14),
    _dropdown('Tipo de sangre', _tiposSangre, _tipoSangre,
      (v) => setState(() => _tipoSangre = v!)),
  ]);

  // ── Paso 1: Credenciales de cuenta ─────────────────────────────────────
  Widget _buildStep1() => Column(children: [
    _field(_userCtrl, 'Nombre de usuario', Icons.alternate_email,
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (v.length < 3)           return 'Mínimo 3 caracteres';
        return null;
      }),
    const SizedBox(height: 14),
    _field(_emailCtrl, 'Correo electrónico', Icons.email_outlined,
      keyboard: TextInputType.emailAddress,
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (!v.contains('@'))       return 'Correo inválido';
        return null;
      }),
    const SizedBox(height: 14),
    CustomTextField(
      controller: _passCtrl,
      label     : 'Contraseña',
      hint      : '••••••••',
      icon      : Icons.lock_outline,
      obscure   : _obscure,
      suffixIcon: IconButton(
        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off,
          color: AppColors.textSecondary),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (v.length < 8)           return 'Mínimo 8 caracteres';
        return null;
      },
    ),
  ]);

  // ── Paso 2: Cobertura de salud (EPS / ARL) ────────────────────────────
  Widget _buildStep2() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(
      padding   : const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color       : AppColors.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border      : Border.all(color: AppColors.secondary.withValues(alpha: 0.25)),
      ),
      child: const Row(children: [
        Icon(Icons.health_and_safety_outlined, color: AppColors.secondary, size: 20),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Esta información ayuda al paramédico a atenderte mejor. Puedes completarla luego en tu perfil.',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.secondary),
          ),
        ),
      ]),
    ),
    const SizedBox(height: 20),

    _field(_epsCtrl, 'EPS (ej: Sura, Nueva EPS...)', Icons.local_hospital_outlined),
    const SizedBox(height: 14),
    _field(_arlCtrl, 'ARL (opcional)', Icons.shield_outlined),
    const SizedBox(height: 14),

    _dropdown('Régimen de salud', _regimenes, _regimen,
      (v) => setState(() => _regimen = v!)),
    const SizedBox(height: 20),

    // Opción de omitir
    Row(children: [
      Checkbox(
        value   : _saltarSalud,
        onChanged: (v) => setState(() => _saltarSalud = v ?? false),
        activeColor: AppColors.primary,
      ),
      const Expanded(
        child: Text('Omitir por ahora, lo completaré en mi perfil',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
            color: AppColors.textSecondary)),
      ),
    ]),
  ]);

  Widget _field(TextEditingController ctrl, String label, IconData icon, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) => CustomTextField(
    controller  : ctrl,
    label       : label,
    icon        : icon,
    keyboardType: keyboard,
    validator   : validator,
  );

  Widget _dropdown(String label, List<String> items, String value,
    ValueChanged<String?> onChange) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items      : items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged  : onChange,
      decoration : InputDecoration(
        labelText     : label,
        border        : OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled        : true,
        fillColor     : AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation      : 0,
        leading        : const BackButton(color: AppColors.primary),
        title          : const Text('Crear cuenta',
          style: TextStyle(fontFamily: 'Poppins',
            color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeInDown(child: _buildStepIndicator()),
                const SizedBox(height: 6),
                FadeInDown(
                  delay: const Duration(milliseconds: 80),
                  child: Text(_stepTitulo(_step),
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                      color: AppColors.textSecondary),
                    textAlign: TextAlign.center),
                ),
                const SizedBox(height: 24),

                FadeInLeft(
                  key: ValueKey(_step),
                  child: _step == 0 ? _buildStep0()
                       : _step == 1 ? _buildStep1()
                                    : _buildStep2(),
                ),

                const SizedBox(height: 32),

                FadeInUp(
                  child: Row(children: [
                    if (_step > 0) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _step--),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side   : const BorderSide(color: AppColors.primary),
                            shape  : RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Atrás',
                            style: TextStyle(fontFamily: 'Poppins',
                              color: AppColors.primary, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: _step < 2
                        ? ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                setState(() => _step++);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape  : RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(_step == 1 ? 'Siguiente' : 'Continuar',
                              style: const TextStyle(fontFamily: 'Poppins',
                                color: Colors.white, fontWeight: FontWeight.w600,
                                fontSize: 16)),
                          )
                        : SosLoadingButton(
                            label    : 'Crear cuenta',
                            loading  : auth.loading,
                            onPressed: _register,
                          ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _stepTitulo(int step) => switch (step) {
    0 => 'Paso 1 de 3 — Datos personales',
    1 => 'Paso 2 de 3 — Credenciales de acceso',
    _ => 'Paso 3 de 3 — Cobertura de salud',
  };

  Widget _buildStepIndicator() => Row(
    children: List.generate(3, (i) => Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height  : 6,
        margin  : const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color       : i <= _step ? AppColors.primary : AppColors.divider,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    )),
  );
}
