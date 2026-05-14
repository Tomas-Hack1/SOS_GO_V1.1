import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/historial_medico.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/paramedic_service.dart';

class HistorialMedicoScreen extends StatefulWidget {
  const HistorialMedicoScreen({super.key});

  @override
  State<HistorialMedicoScreen> createState() => _HistorialMedicoScreenState();
}

class _HistorialMedicoScreenState extends State<HistorialMedicoScreen> {
  HistorialMedico? _historial;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final h = await ParamedicService.getMiHistorial();
    if (mounted) setState(() { _historial = h; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;

    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    final h = _historial ?? HistorialMedico.empty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ── Encabezado ─────────────────────────────────────────────
          _SectionHeader(
            icon : Icons.assignment,
            title: 'Perfil Medico',
          ),
          const SizedBox(height: 12),

          // ── Información personal ───────────────────────────────────
          _MedCard(
            icon : Icons.person,
            title: 'INFORMACIÓN PERSONAL',
            items: [
              'Nombre: ${usuario?.nombreCompleto ?? '---'}',
              'Tipo sangre: ${usuario?.tipoSangre ?? '---'}',
              if (h.edad != null) 'Edad: ${h.edad}',
            ],
            hasPhoto: true,
          ),

          // ── Alergias ───────────────────────────────────────────────
          _MedCard(
            icon : Icons.warning_amber_rounded,
            title: 'ALERGIAS CONOCIDAS',
            items: h.alergias.isEmpty ? ['Sin alergias registradas'] : h.alergias,
            iconColor: Colors.redAccent,
          ),

          // ── Condiciones médicas ────────────────────────────────────
          _MedCard(
            icon : Icons.favorite,
            title: 'CONDICIONES MÉDICAS',
            items: h.condicionesMedicas.isEmpty
                ? ['Sin condiciones registradas'] : h.condicionesMedicas,
            iconColor: AppColors.primary,
          ),

          // ── Medicamentos ───────────────────────────────────────────
          _MedCard(
            icon : Icons.medication,
            title: 'MEDICAMENTOS ACTUALES',
            items: h.medicamentos.isEmpty
                ? ['Sin medicamentos registrados'] : h.medicamentos,
            iconColor: Colors.pinkAccent,
          ),

          // ── Historial quirúrgico ───────────────────────────────────
          _MedCard(
            icon : Icons.vaccines,
            title: 'HISTORIAL QUIRÚRGICO',
            items: h.historialQuirurgico.isEmpty
                ? ['Sin cirugías registradas'] : h.historialQuirurgico,
            iconColor: Colors.deepPurple,
          ),

          // ── Cobertura de salud ─────────────────────────────────────
          _MedCard(
            icon : Icons.person_2,
            title: 'COBERTURA DE SALUD',
            items: [
              if (h.regimen != null)   'Régimen: ${h.regimen}',
              if (h.eps     != null)   'EPS Actual: ${h.eps}',
              if (h.arl     != null)   'ARL: ${h.arl}',
              'SOAT Vigente: ${h.soatVigente ? 'Sí' : 'No'}',
              'Donante de Órganos: ${h.donanteOrganos ? 'Sí' : 'No'}',
            ],
            iconColor: AppColors.secondary,
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ── Encabezado de sección ─────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String   title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) => Container(
    padding    : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration : BoxDecoration(
      color       : const Color(0xFFFFEBEE),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
      Icon(icon, color: AppColors.primary, size: 24),
      const SizedBox(width: 12),
      Text(title,
        style: const TextStyle(
          fontFamily: 'Poppins', fontWeight: FontWeight.w700,
          fontSize: 16, color: AppColors.textPrimary)),
    ]),
  );
}

// ── Tarjeta de información médica ─────────────────────────────────────────────
class _MedCard extends StatelessWidget {
  final IconData icon;
  final String   title;
  final List<String> items;
  final Color    iconColor;
  final bool     hasPhoto;

  const _MedCard({
    required this.icon,
    required this.title,
    required this.items,
    this.iconColor = AppColors.primary,
    this.hasPhoto  = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin    : const EdgeInsets.only(bottom: 12),
    padding   : const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color       : const Color(0xFFFFEBEE),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (hasPhoto)
        Container(
          width: 50, height: 50,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.secondary.withValues(alpha: 0.2),
          ),
          child: const Icon(Icons.person, color: AppColors.secondary, size: 28),
        )
      else
        Container(
          width: 44, height: 44,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: iconColor.withValues(alpha: 0.12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
            style: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w700,
              fontSize: 12, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('• ', style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
              Expanded(child: Text(item,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13))),
            ]),
          )),
        ]),
      ),
    ]),
  );
}
