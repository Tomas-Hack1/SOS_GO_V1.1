import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/password_reset_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/sos_loading_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Paso 1: email | Paso 2: código + nueva contraseña
  int     _paso    = 1;
  bool    _loading = false;
  String  _email   = '';

  // Controllers paso 1
  final _emailCtrl = TextEditingController();
  final _formKey1  = GlobalKey<FormState>();

  // Controllers paso 2
  final _codigoCtrl   = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  final _formKey2     = GlobalKey<FormState>();
  bool  _obscure1     = true;
  bool  _obscure2     = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codigoCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _solicitarCodigo() async {
    if (!_formKey1.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final msg = await PasswordResetService.solicitar(_emailCtrl.text.trim());
      _email = _emailCtrl.text.trim();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.success));
        setState(() { _paso = 2; _loading = false; });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error));
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _resetearPassword() async {
    if (!_formKey2.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final msg = await PasswordResetService.resetear(
        email        : _email,
        codigo       : _codigoCtrl.text.trim(),
        nuevaPassword: _passCtrl.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.success));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error));
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation      : 0,
        leading        : BackButton(color: AppColors.primary),
        title          : Text(
          _paso == 1 ? 'Recuperar contraseña' : 'Nueva contraseña',
          style: const TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w600, color: AppColors.textPrimary,
            fontSize: 18)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: _paso == 1 ? _buildPaso1() : _buildPaso2(),
        ),
      ),
    );
  }

  Widget _buildPaso1() => Form(
    key: _formKey1,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 20),

      FadeInDown(
        child: Container(
          padding   : const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color       : AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            const Icon(Icons.lock_reset, color: AppColors.primary, size: 48),
            const SizedBox(height: 12),
            const Text('Ingresa tu correo registrado',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Poppins', fontSize: 16,
                fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            const Text(
              'Te enviaremos un código de 6 dígitos para restablecer tu contraseña',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                color: AppColors.textSecondary)),
          ]),
        ),
      ),

      const SizedBox(height: 32),

      FadeInLeft(delay: const Duration(milliseconds: 200), child:
        CustomTextField(
          controller  : _emailCtrl,
          label       : 'Correo electrónico',
          hint        : 'tu@correo.com',
          icon        : Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator   : (v) {
            if (v == null || v.isEmpty) return 'Campo requerido';
            if (!v.contains('@'))       return 'Correo inválido';
            return null;
          },
        ),
      ),

      const SizedBox(height: 28),

      FadeInUp(delay: const Duration(milliseconds: 300), child:
        SosLoadingButton(
          label    : 'Enviar código',
          loading  : _loading,
          onPressed: _solicitarCodigo,
        ),
      ),
    ]),
  );

  Widget _buildPaso2() => Form(
    key: _formKey2,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 10),

      FadeInDown(
        child: Container(
          padding   : const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color       : AppColors.success.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border      : Border.all(
              color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.mark_email_read, color: AppColors.success, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Código enviado a $_email\nRevisa tu bandeja de entrada',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.success)),
            ),
          ]),
        ),
      ),

      const SizedBox(height: 24),

      // Código OTP
      FadeInLeft(delay: const Duration(milliseconds: 100), child:
        CustomTextField(
          controller  : _codigoCtrl,
          label       : 'Código de 6 dígitos',
          hint        : '123456',
          icon        : Icons.pin_outlined,
          keyboardType: TextInputType.number,
          validator   : (v) {
            if (v == null || v.isEmpty)  return 'Campo requerido';
            if (v.length != 6)           return 'Debe tener 6 dígitos';
            return null;
          },
        ),
      ),
      const SizedBox(height: 14),

      // Nueva contraseña
      FadeInLeft(delay: const Duration(milliseconds: 200), child:
        CustomTextField(
          controller : _passCtrl,
          label      : 'Nueva contraseña',
          hint       : '••••••••',
          icon       : Icons.lock_outline,
          obscure    : _obscure1,
          suffixIcon : IconButton(
            icon: Icon(_obscure1 ? Icons.visibility : Icons.visibility_off,
              color: AppColors.textSecondary),
            onPressed: () => setState(() => _obscure1 = !_obscure1),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Campo requerido';
            if (v.length < 8)           return 'Mínimo 8 caracteres';
            return null;
          },
        ),
      ),
      const SizedBox(height: 14),

      // Confirmar contraseña
      FadeInLeft(delay: const Duration(milliseconds: 300), child:
        CustomTextField(
          controller : _confirmCtrl,
          label      : 'Confirmar contraseña',
          hint       : '••••••••',
          icon       : Icons.lock_outline,
          obscure    : _obscure2,
          suffixIcon : IconButton(
            icon: Icon(_obscure2 ? Icons.visibility : Icons.visibility_off,
              color: AppColors.textSecondary),
            onPressed: () => setState(() => _obscure2 = !_obscure2),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Campo requerido';
            if (v != _passCtrl.text)    return 'Las contraseñas no coinciden';
            return null;
          },
        ),
      ),

      const SizedBox(height: 28),

      FadeInUp(delay: const Duration(milliseconds: 400), child:
        SosLoadingButton(
          label    : 'Cambiar contraseña',
          loading  : _loading,
          onPressed: _resetearPassword,
        ),
      ),

      const SizedBox(height: 16),

      FadeInUp(delay: const Duration(milliseconds: 500), child:
        TextButton(
          onPressed: () => setState(() { _paso = 1; _codigoCtrl.clear(); }),
          child: const Text('¿No recibiste el código? Reenviar',
            style: TextStyle(fontFamily: 'Poppins',
              color: AppColors.primary, fontSize: 13)),
        ),
      ),
    ]),
  );
}
