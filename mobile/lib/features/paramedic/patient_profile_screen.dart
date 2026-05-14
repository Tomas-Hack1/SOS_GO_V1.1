import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/historial_medico.dart';

class PatientProfileScreen extends StatelessWidget {
  final String        nombrePaciente;
  final HistorialMedico historial;
  final String?       tipoSangre;

  const PatientProfileScreen({
    super.key,
    required this.nombrePaciente,
    required this.historial,
    this.tipoSangre,
  });

  @override
  Widget build(BuildContext context) {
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
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Encabezado
          _card(
            icon : Icons.assignment,
            title: 'Perfil Medico Paciente',
            child: const SizedBox.shrink(),
            header: true,
          ),
          const SizedBox(height: 12),
          _card(
            icon : Icons.person,
            title: 'INFORMACIÓN PERSONAL',
            child: _items([
              'Nombre: $nombrePaciente',
              if (historial.edad != null) 'Edad: ${historial.edad} años',
              if (tipoSangre != null) 'Tipo de sangre: $tipoSangre',
            ]),
            hasPhoto: true,
          ),
          _card(
            icon : Icons.warning_amber_rounded,
            title: 'ALERGIAS CONOCIDAS',
            iconColor: Colors.redAccent,
            child: _items(
              historial.alergias.isEmpty ? ['Sin alergias registradas']
                                         : historial.alergias),
          ),
          _card(
            icon : Icons.favorite,
            title: 'CONDICIONES MÉDICAS',
            iconColor: AppColors.primary,
            child: _items(
              historial.condicionesMedicas.isEmpty
                  ? ['Sin condiciones registradas'] : historial.condicionesMedicas),
          ),
          _card(
            icon : Icons.medication,
            title: 'MEDICAMENTOS ACTUALES',
            iconColor: Colors.pinkAccent,
            child: _items(
              historial.medicamentos.isEmpty
                  ? ['Sin medicamentos registrados'] : historial.medicamentos),
          ),
          _card(
            icon : Icons.vaccines,
            title: 'HISTORIAL QUIRÚRGICO',
            iconColor: Colors.deepPurple,
            child: _items(
              historial.historialQuirurgico.isEmpty
                  ? ['Sin cirugías registradas'] : historial.historialQuirurgico),
          ),
          _card(
            icon : Icons.person_2,
            title: 'COBERTURA DE SALUD',
            iconColor: AppColors.secondary,
            child: _items([
              if (historial.regimen != null) 'Régimen: ${historial.regimen}',
              if (historial.eps     != null) 'EPS Actual: ${historial.eps}',
              if (historial.arl     != null) 'ARL: ${historial.arl}',
              'SOAT Vigente: ${historial.soatVigente ? 'Sí' : 'No'}',
              'Donante de Órganos: ${historial.donanteOrganos ? 'Sí' : 'No'}',
            ]),
          ),
          if (historial.contactosEmergencia.isNotEmpty)
            _card(
              icon     : Icons.phone,
              title    : 'CONTACTOS DE EMERGENCIA',
              iconColor: const Color(0xFF43A047),
              child    : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: historial.contactosEmergencia.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor:
                          const Color(0xFF43A047).withValues(alpha: 0.12),
                      child: Text(
                        c.nombre.isNotEmpty ? c.nombre[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 13, color: Color(0xFF43A047))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${c.nombre} (${c.relacion})',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(c.telefono,
                          style: const TextStyle(
                            fontFamily: 'Poppins', fontSize: 12,
                            color: AppColors.textSecondary)),
                      ],
                    )),
                    Icon(Icons.phone, color: const Color(0xFF43A047), size: 18),
                  ]),
                )).toList(),
              ),
            ),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _items(List<String> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: items.map((e) => Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('• ', style: TextStyle(fontFamily: 'Poppins', fontSize: 13)),
        Expanded(child: Text(e,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13))),
      ]),
    )).toList(),
  );

  Widget _card({
    required IconData icon,
    required String   title,
    required Widget   child,
    Color   iconColor = AppColors.primary,
    bool    hasPhoto  = false,
    bool    header    = false,
  }) =>
      Container(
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
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                style: TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: header ? 16 : 12)),
              if (!header) ...[const SizedBox(height: 6), child],
            ],
          )),
        ]),
      );
}
