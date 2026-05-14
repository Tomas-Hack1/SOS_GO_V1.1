import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/paramedic_provider.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  String? _estadoPaciente;
  final _notasCtrl = TextEditingController();

  @override
  void dispose() {
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _finalizar() async {
    if (_estadoPaciente == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona el estado del paciente')));
      return;
    }
    final prov = context.read<ParamedicProvider>();
    final ok   = await prov.finalizarServicio(
      estadoPaciente: _estadoPaciente!,
      notas         : _notasCtrl.text.isEmpty ? null : _notasCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else if (prov.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.error!), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov     = context.watch<ParamedicProvider>();
    final paramedic = context.watch<AuthProvider>().usuario;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: const BackButton(color: Colors.white),
        title: RichText(
          text: const TextSpan(children: [
            TextSpan(text: 'SOS',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w900,
                fontSize: 20, color: Colors.white)),
            TextSpan(text: ' Go',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w900,
                fontSize: 20, color: Color(0xFF76C442))),
          ]),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text('SERVICIO',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w900,
                fontSize: 28, color: AppColors.primary)),
            const SizedBox(height: 24),

            const Text('Estado paciente:',
              style: TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                fontSize: 16)),
            const SizedBox(height: 16),

            // ── Selector estado ──────────────────────────────────────
            Row(children: [
              _EstadoBtn(
                label   : 'ESTABLE',
                color   : AppColors.success,
                icon    : Icons.check_circle,
                selected: _estadoPaciente == 'estable',
                onTap   : () => setState(() => _estadoPaciente = 'estable'),
              ),
              const SizedBox(width: 10),
              _EstadoBtn(
                label   : 'CRITICO',
                color   : AppColors.warning,
                icon    : Icons.warning,
                selected: _estadoPaciente == 'critico',
                onTap   : () => setState(() => _estadoPaciente = 'critico'),
              ),
              const SizedBox(width: 10),
              _EstadoBtn(
                label   : 'FALLECIDO',
                color   : AppColors.error,
                icon    : Icons.cancel,
                selected: _estadoPaciente == 'fallecido',
                onTap   : () => setState(() => _estadoPaciente = 'fallecido'),
              ),
            ]),
            const SizedBox(height: 24),

            // ── Botón finalizar ──────────────────────────────────────
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: prov.loading ? null : _finalizar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                ),
                child: prov.loading
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('FINALIZAR SERVICIO',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w800,
                        fontSize: 16, letterSpacing: 1)),
              ),
            ),
            const SizedBox(height: 20),

            // ── Nombre paramédico ─────────────────────────────────────
            Text('Nombre paramedico: ${paramedic?.nombreCompleto ?? '---'}',
              style: const TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                fontSize: 14)),
            const SizedBox(height: 16),

            // ── Notas ─────────────────────────────────────────────────
            Container(
              padding   : const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color       : const Color(0xFFFFF8F0),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Text('Notas del paramedico',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                        fontSize: 14, color: AppColors.primary)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _notasCtrl.clear(),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notasCtrl,
                    maxLines  : 5,
                    textAlign : TextAlign.center,
                    style     : const TextStyle(fontFamily: 'Poppins', fontSize: 14),
                    decoration: const InputDecoration(
                      hintText    : 'Escribe las notas del servicio...',
                      border      : InputBorder.none,
                      hintStyle   : TextStyle(
                        fontFamily: 'Poppins', color: Colors.black38, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _EstadoBtn extends StatelessWidget {
  final String   label;
  final Color    color;
  final IconData icon;
  final bool     selected;
  final VoidCallback onTap;

  const _EstadoBtn({
    required this.label,
    required this.color,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color      : selected ? color.withValues(alpha: 0.12) : Colors.white,
          border     : Border.all(
            color: selected ? color : AppColors.divider,
            width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 6),
          Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w700,
              fontSize: 11, color: color)),
        ]),
      ),
    ),
  );
}
