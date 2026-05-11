import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../widgets/sos_logo.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../home/home_screen.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/sos_loading_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  bool  _obscure    = true;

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
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppColors.error),
      );
      auth.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation      : 0,
        leading        : BackButton(color: AppColors.primary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // Logo / titulo
                FadeInDown(
                  child: Column(
                    children: [
                      const SosLogo(size: 100),
                      const SizedBox(height: 20),
                      Text('SOS Go',
                        style: TextStyle(fontFamily: 'Poppins', 
                          fontSize: 32, fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text('Emergencias médicas al instante',
                        style: TextStyle(fontFamily: 'Poppins', 
                          fontSize: 14, color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 48),

                FadeInLeft(delay: const Duration(milliseconds: 200), child:
                  Text('Iniciar sesión',
                    style: TextStyle(fontFamily: 'Poppins', 
                      fontSize: 22, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                FadeInLeft(delay: const Duration(milliseconds: 300), child:
                  CustomTextField(
                    controller   : _emailCtrl,
                    label        : 'Correo electrónico',
                    hint         : 'tu@correo.com',
                    icon         : Icons.email_outlined,
                    keyboardType : TextInputType.emailAddress,
                    validator    : (v) {
                      if (v == null || v.isEmpty) return 'Campo requerido';
                      if (!v.contains('@'))       return 'Correo inválido';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 16),

                FadeInLeft(delay: const Duration(milliseconds: 400), child:
                  CustomTextField(
                    controller : _passCtrl,
                    label      : 'Contraseña',
                    hint       : '••••••••',
                    icon       : Icons.lock_outline,
                    obscure    : _obscure,
                    suffixIcon : IconButton(
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.textSecondary),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty)  return 'Campo requerido';
                      if (v.length < 8)             return 'Mínimo 8 caracteres';
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 32),

                FadeInUp(delay: const Duration(milliseconds: 500), child:
                  SosLoadingButton(
                    label  : 'Ingresar',
                    loading: auth.loading,
                    onPressed: _login,
                  ),
                ),

                const SizedBox(height: 12),

                // Olvidé mi contraseña
                FadeInUp(delay: const Duration(milliseconds: 550), child:
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                      child: Text('¿Olvidaste tu contraseña?',
                        style: TextStyle(fontFamily: 'Poppins',
                          color: AppColors.primary, fontSize: 13,
                          fontWeight: FontWeight.w500)),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                FadeInUp(delay: const Duration(milliseconds: 600), child:
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('¿No tienes cuenta? ',
                        style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary)),
                      GestureDetector(
                        onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen())),
                        child: Text('Regístrate',
                          style: TextStyle(fontFamily: 'Poppins',
                            color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ),
                    ],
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
