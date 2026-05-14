import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../widgets/sos_loading_button.dart';
import '../paramedic/paramedic_shell.dart';

class ParamedicLoginScreen extends StatefulWidget {
  const ParamedicLoginScreen({super.key});

  @override
  State<ParamedicLoginScreen> createState() => _ParamedicLoginScreenState();
}

class _ParamedicLoginScreenState extends State<ParamedicLoginScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passCtrl     = TextEditingController();
  bool  _obscure      = true;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    // Usa loginParamedico → POST /api/auth/paramedico/login
    // con campos username_paramedico + password_paramedico
    final ok = await auth.loginParamedico(
      _usernameCtrl.text.trim(),
      _passCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ParamedicShell()),
        (_) => false,
      );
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
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // ── Icono ambulancia ─────────────────────────────────────
                FadeInDown(
                  child: Center(
                    child: Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        color       : const Color(0xFF1A2B47),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(Icons.airport_shuttle,
                        color: Colors.white, size: 58),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                FadeInDown(
                  delay: const Duration(milliseconds: 100),
                  child: const Text('PORTAL PARAMÉDICO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily   : 'Poppins',
                      fontSize     : 26,
                      fontWeight   : FontWeight.w900,
                      color        : Colors.white,
                      letterSpacing: 1,
                    )),
                ),
                const SizedBox(height: 6),
                FadeInDown(
                  delay: const Duration(milliseconds: 150),
                  child: const Text('SOS GO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily   : 'Poppins',
                      fontSize     : 14,
                      color        : Colors.white54,
                      letterSpacing: 4,
                      fontWeight   : FontWeight.w600,
                    )),
                ),

                const SizedBox(height: 48),
                Container(height: 1, color: const Color(0xFF1E3A5F)),
                const SizedBox(height: 28),

                // ── Usuario (username, NO email) ─────────────────────────
                FadeInLeft(
                  delay: const Duration(milliseconds: 200),
                  child: const Text('USUARIO',
                    style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 11,
                      color: Colors.white54, letterSpacing: 2,
                      fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 8),
                FadeInLeft(
                  delay: const Duration(milliseconds: 240),
                  child: _DarkField(
                    controller: _usernameCtrl,
                    hint      : 'Tu nombre de usuario',
                    icon      : Icons.person_outline,
                    validator : (v) =>
                      (v == null || v.isEmpty) ? 'Campo requerido' : null,
                  ),
                ),
                const SizedBox(height: 20),

                // ── Contraseña ───────────────────────────────────────────
                FadeInLeft(
                  delay: const Duration(milliseconds: 280),
                  child: const Text('CONTRASEÑA',
                    style: TextStyle(
                      fontFamily: 'Poppins', fontSize: 11,
                      color: Colors.white54, letterSpacing: 2,
                      fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 8),
                FadeInLeft(
                  delay: const Duration(milliseconds: 320),
                  child: _DarkField(
                    controller: _passCtrl,
                    hint      : '••••••••',
                    icon      : Icons.lock_outline,
                    obscure   : _obscure,
                    suffix    : IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white38, size: 20),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Campo requerido';
                      if (v.length < 6) return 'Mínimo 6 caracteres';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 32),

                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: SosLoadingButton(
                    label    : 'INGRESAR',
                    loading  : auth.loading,
                    onPressed: _login,
                  ),
                ),
                const SizedBox(height: 16),

                FadeInUp(
                  delay: const Duration(milliseconds: 460),
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white60,
                      side   : const BorderSide(
                        color: Color(0xFF1E3A5F), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape  : RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('← Volver',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Campo oscuro ──────────────────────────────────────────────────────────────
class _DarkField extends StatelessWidget {
  final TextEditingController      controller;
  final String                     hint;
  final IconData                   icon;
  final bool                       obscure;
  final Widget?                    suffix;
  final String? Function(String?)? validator;

  const _DarkField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure  = false,
    this.suffix,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller  : controller,
      obscureText : obscure,
      validator   : validator,
      style       : const TextStyle(
        fontFamily: 'Poppins', color: Colors.white, fontSize: 14),
      decoration  : InputDecoration(
        hintText      : hint,
        hintStyle     : const TextStyle(
          fontFamily: 'Poppins', color: Colors.white38),
        prefixIcon    : Icon(icon, color: Colors.white38, size: 20),
        suffixIcon    : suffix,
        filled        : true,
        fillColor     : const Color(0xFF1A2B47),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide  : BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide  : BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide  : const BorderSide(
            color: AppColors.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide  : const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide  : const BorderSide(color: Colors.red)),
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
    );
  }
}
