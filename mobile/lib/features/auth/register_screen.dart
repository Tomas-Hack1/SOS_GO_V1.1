import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../widgets/sos_loading_button.dart';
import '../user/user_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _apellCtrl  = TextEditingController();
  final _userCtrl   = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _docCtrl    = TextEditingController();
  final _telCtrl    = TextEditingController();
  final _epsCtrl    = TextEditingController();

  String _tipoDoc    = 'CC';
  String _tipoSangre = 'O+';
  bool   _obscure    = true;

  final _tiposDoc    = ['CC', 'TI', 'CE', 'PA'];
  final _tiposSangre = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void dispose() {
    for (final c in [_nombreCtrl, _apellCtrl, _userCtrl, _emailCtrl,
                     _passCtrl, _docCtrl, _telCtrl, _epsCtrl]) {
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
    if (ok) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const UserShell()), (_) => false);
    } else if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppColors.error));
      auth.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end  : Alignment.bottomCenter,
            colors: [Color(0xFFFFCDD2), Color(0xFFD32F2F)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  FadeInDown(
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        Text('Crear una\ncuenta nueva',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins', fontSize: 28,
                            fontWeight: FontWeight.w800, color: Colors.black87,
                            height: 1.2)),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text('¿Ya estás registrado? Inicia sesión aquí.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins', fontSize: 13,
                              color: Colors.black54)),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  // Campos
                  _label('NOMBRE'),
                  _field(_nombreCtrl, 'MARIA CAMILA', Icons.person_outline,
                    validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null),
                  const SizedBox(height: 12),

                  _label('APELLIDOS'),
                  _field(_apellCtrl, 'MENDEZ CORTES', Icons.person_outline,
                    validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null),
                  const SizedBox(height: 12),

                  _label('TIPO DE SANGRE'),
                  _dropdown(_tiposSangre, _tipoSangre,
                    (v) => setState(() => _tipoSangre = v!)),
                  const SizedBox(height: 12),

                  _label('TIPO DOCUMENTO'),
                  _dropdown(_tiposDoc, _tipoDoc,
                    (v) => setState(() => _tipoDoc = v!)),
                  const SizedBox(height: 12),

                  _label('NUMERO DE DOCUMENTO'),
                  _field(_docCtrl, '3124205675', Icons.badge_outlined,
                    keyboard: TextInputType.number,
                    validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null),
                  const SizedBox(height: 12),

                  _label('CONTACTO DE EMERGENCIA'),
                  _field(_telCtrl, '3124205675', Icons.phone_outlined,
                    keyboard: TextInputType.phone,
                    validator: (v) => (v == null || v.length < 7) ? 'Teléfono inválido' : null),
                  const SizedBox(height: 12),

                  _label('EPS AFILIADA'),
                  _field(_epsCtrl, 'EPS', Icons.local_hospital_outlined),
                  const SizedBox(height: 12),

                  _label('USUARIO'),
                  _field(_userCtrl, 'nombre_usuario', Icons.alternate_email,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (v.length < 3) return 'Mínimo 3 caracteres';
                      return null;
                    }),
                  const SizedBox(height: 12),

                  _label('EMAIL'),
                  _field(_emailCtrl, 'correo@ejemplo.com', Icons.email_outlined,
                    keyboard: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (!v.contains('@')) return 'Email inválido';
                      return null;
                    }),
                  const SizedBox(height: 12),

                  _label('CONTRASEÑA'),
                  TextFormField(
                    controller   : _passCtrl,
                    obscureText  : _obscure,
                    style        : const TextStyle(fontFamily: 'Poppins'),
                    validator    : (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (v.length < 8) return 'Mínimo 8 caracteres';
                      return null;
                    },
                    decoration: _fieldDecoration('••••••••', Icons.lock_outline,
                      suffix: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                          color: Colors.black45, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Botón registrarse
                  FadeInUp(
                    child: SosLoadingButton(
                      label    : 'CREAR CUENTA',
                      loading  : auth.loading,
                      onPressed: _register,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(text,
      style: const TextStyle(
        fontFamily   : 'Poppins',
        fontSize     : 11,
        fontWeight   : FontWeight.w700,
        color        : Colors.black54,
        letterSpacing: 1.2,
      )),
  );

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller  : ctrl,
        keyboardType: keyboard,
        validator   : validator,
        style       : const TextStyle(fontFamily: 'Poppins', fontSize: 14),
        decoration  : _fieldDecoration(hint, icon),
      );

  InputDecoration _fieldDecoration(String hint, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        hintText      : hint,
        hintStyle     : const TextStyle(fontFamily: 'Poppins', color: Colors.black38, fontSize: 13),
        prefixIcon    : Icon(icon, color: Colors.black38, size: 20),
        suffixIcon    : suffix,
        filled        : true,
        fillColor     : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border        : OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide  : BorderSide.none,
        ),
        enabledBorder : OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide  : BorderSide.none,
        ),
        focusedBorder : OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide  : const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
        ),
        errorBorder   : OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide  : const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide  : const BorderSide(color: Colors.red),
        ),
      );

  Widget _dropdown(
    List<String> items,
    String value,
    ValueChanged<String?> onChange,
  ) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        items     : items
            .map((e) => DropdownMenuItem(value: e, child: Text(e,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 14))))
            .toList(),
        onChanged : onChange,
        decoration: InputDecoration(
          filled       : true,
          fillColor    : Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border       : OutlineInputBorder(
            borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide  : const BorderSide(color: Color(0xFFD32F2F), width: 1.5)),
        ),
      );
}
