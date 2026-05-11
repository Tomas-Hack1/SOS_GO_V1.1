import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_paramedico_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/sos_loading_button.dart';
import '../paramedico/home_paramedico_screen.dart';

class LoginParamedicoScreen extends StatefulWidget {
  const LoginParamedicoScreen({super.key});

  @override
  State<LoginParamedicoScreen> createState() => _LoginParamedicoScreenState();
}

class _LoginParamedicoScreenState extends State<LoginParamedicoScreen> {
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

    final auth = context.read<AuthParamedicoProvider>();
    final ok   = await auth.login(
      _usernameCtrl.text.trim(),
      _passCtrl.text,
    );

    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeParamedicoScreen()),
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
    final auth = context.watch<AuthParamedicoProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation      : 0,
        leading        : BackButton(color: AppColors.secondary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // Encabezado
                FadeInDown(
                  child: Column(
                    children: [
                      Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.secondary, const Color(0xFF0D47A1)],
                            begin : Alignment.topLeft,
                            end   : Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.local_hospital, color: Colors.white, size: 48),
                      ),
                      const SizedBox(height: 20),
                      Text('Portal Paramédico',
                        style: TextStyle(
                          fontFamily : 'Poppins',
                          fontSize   : 26,
                          fontWeight : FontWeight.w700,
                          color      : AppColors.secondary,
                        ),
                      ),
                      Text('Ingresa con tus credenciales institucionales',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize  : 13,
                          color     : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 48),

                FadeInLeft(delay: const Duration(milliseconds: 200), child:
                  Text('Iniciar sesión',
                    style: TextStyle(
                      fontFamily : 'Poppins',
                      fontSize   : 20,
                      fontWeight : FontWeight.w600,
                      color      : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                FadeInLeft(delay: const Duration(milliseconds: 300), child:
                  CustomTextField(
                    controller : _usernameCtrl,
                    label      : 'Usuario',
                    hint       : 'tu.usuario',
                    icon       : Icons.badge_outlined,
                    validator  : (v) {
                      if (v == null || v.isEmpty) return 'Campo requerido';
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
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Campo requerido';
                      if (v.length < 6)           return 'Mínimo 6 caracteres';
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 36),

                FadeInUp(delay: const Duration(milliseconds: 500), child:
                  _ParamedicoLoginButton(
                    loading  : auth.loading,
                    onPressed: _login,
                  ),
                ),

                const SizedBox(height: 32),

                FadeInUp(delay: const Duration(milliseconds: 600), child:
                  Container(
                    padding     : const EdgeInsets.all(16),
                    decoration  : BoxDecoration(
                      color       : AppColors.secondary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border      : Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.secondary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Las credenciales son asignadas por el administrador del sistema.',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize  : 12,
                              color     : AppColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _ParamedicoLoginButton extends StatelessWidget {
  final bool     loading;
  final VoidCallback onPressed;

  const _ParamedicoLoginButton({required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          shape          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation      : 2,
        ),
        child: loading
          ? const SizedBox(
              width : 22, height: 22,
              child : CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
            )
          : Text('Ingresar',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize  : 16,
              ),
            ),
      ),
    );
  }
}
