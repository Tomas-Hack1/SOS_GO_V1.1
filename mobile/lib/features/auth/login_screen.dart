import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../widgets/sos_loading_button.dart';
import '../user/user_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool  _obscure   = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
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
    final auth   = context.watch<AuthProvider>();
    final size   = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: SizedBox(
          height: size.height,
          child: Stack(
            children: [
              // ── Fondo semielipse rojo ────────────────────────────────────
              Positioned(
                top: 0, left: 0, right: 0,
                child: Container(
                  height: size.height * 0.52,
                  decoration: const BoxDecoration(
                    color        : Colors.black,
                    borderRadius : BorderRadius.vertical(bottom: Radius.circular(48)),
                  ),
                ),
              ),

              // ── Logo area ────────────────────────────────────────────────
              Positioned(
                top: 60, left: 0, right: 0,
                child: FadeInDown(
                  child: Column(
                    children: [
                      // Cruz roja + ambulancia
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 90, height: 90,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD32F2F),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Icon(Icons.local_hospital,
                              color: Colors.white, size: 48),
                        ],
                      ),
                      const SizedBox(height: 14),
                      RichText(
                        text: const TextSpan(children: [
                          TextSpan(
                            text : 'SOS',
                            style: TextStyle(
                              fontFamily : 'Poppins', fontSize: 32,
                              fontWeight : FontWeight.w900, color: Colors.white),
                          ),
                          TextSpan(
                            text : ' Go',
                            style: TextStyle(
                              fontFamily : 'Poppins', fontSize: 32,
                              fontWeight : FontWeight.w900,
                              color      : Color(0xFF76C442)),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 4),
                      const Icon(Icons.location_on, color: Colors.white70, size: 18),
                    ],
                  ),
                ),
              ),

              // ── Formulario (panel inferior) ──────────────────────────────
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 36, 28, 40),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end  : Alignment.bottomCenter,
                      colors: [Color(0xFFFFCDD2), Color(0xFFD32F2F)],
                    ),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FadeInUp(
                          delay: const Duration(milliseconds: 100),
                          child: const Text('SALVA TU VIDA',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily : 'Poppins', fontSize: 26,
                              fontWeight : FontWeight.w900, color: Colors.black87)),
                        ),
                        const SizedBox(height: 4),
                        FadeInUp(
                          delay: const Duration(milliseconds: 150),
                          child: const Text('PIDE TU AMBULANCIA',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily   : 'Poppins', fontSize: 12,
                              letterSpacing: 2, color: Colors.black54,
                              fontWeight   : FontWeight.w600)),
                        ),
                        const SizedBox(height: 28),

                        // Email
                        FadeInUp(
                          delay: const Duration(milliseconds: 200),
                          child: _InputField(
                            controller  : _emailCtrl,
                            hint        : 'Correo electrónico',
                            icon        : Icons.email_outlined,
                            keyboard    : TextInputType.emailAddress,
                            validator   : (v) {
                              if (v == null || v.isEmpty) return 'Campo requerido';
                              if (!v.contains('@') || !v.contains('.')) {
                                return 'Ingresa un correo válido';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Contraseña
                        FadeInUp(
                          delay: const Duration(milliseconds: 280),
                          child: _InputField(
                            controller: _passCtrl,
                            hint      : 'Password',
                            icon      : Icons.lock_outline,
                            obscure   : _obscure,
                            suffix    : IconButton(
                              icon: Icon(
                                _obscure ? Icons.visibility_off : Icons.visibility,
                                color: Colors.black45, size: 20),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Campo requerido';
                              if (v.length < 6) return 'Mínimo 6 caracteres';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Botones LOGIN / REGISTER
                        FadeInUp(
                          delay: const Duration(milliseconds: 360),
                          child: Row(children: [
                            Expanded(
                              child: SosLoadingButton(
                                label  : 'LOGIN',
                                loading: auth.loading,
                                onPressed: _login,
                                color  : const Color(0xFFF57C00),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.push(context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterScreen())),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side   : const BorderSide(color: Color(0xFFF57C00), width: 2),
                                  backgroundColor: const Color(0xFFF57C00),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape  : RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)),
                                ),
                                child: const Text('REGISTER',
                                  style: TextStyle(
                                    fontFamily : 'Poppins',
                                    fontWeight : FontWeight.w800,
                                    fontSize   : 14,
                                    letterSpacing: 1)),
                              ),
                            ),
                          ]),
                        ),

                        const SizedBox(height: 16),
                        FadeInUp(
                          delay: const Duration(milliseconds: 420),
                          child: GestureDetector(
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen())),
                            child: const Text(
                              "Don't have an account? Sign Up",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins', fontSize: 13,
                                color: Colors.black54)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Input field reutilizable ──────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String              hint;
  final IconData            icon;
  final bool                obscure;
  final Widget?             suffix;
  final TextInputType       keyboard;
  final String? Function(String?)? validator;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure  = false,
    this.suffix,
    this.keyboard = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller    : controller,
      obscureText   : obscure,
      keyboardType  : keyboard,
      validator     : validator,
      style         : const TextStyle(fontFamily: 'Poppins', fontSize: 14),
      decoration    : InputDecoration(
        hintText    : hint,
        hintStyle   : const TextStyle(fontFamily: 'Poppins', color: Colors.black38),
        prefixIcon  : Icon(icon, color: Colors.black45, size: 20),
        suffixIcon  : suffix,
        filled      : true,
        fillColor   : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border      : OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide  : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide  : BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide  : const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide  : const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide  : const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}
