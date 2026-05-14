import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'guia_pa_detail_screen.dart';

class GuiaPaScreen extends StatelessWidget {
  /// Cuando se usa dentro de un DraggableScrollableSheet se pasa el controller
  final ScrollController? scrollController;
  const GuiaPaScreen({super.key, this.scrollController});

  static const List<GuiaPA> _guias = [
    GuiaPA(
      titulo    : 'Paro Cardíaco (RCP)',
      icono     : Icons.favorite,
      color     : Color(0xFFD32F2F),
      videoId   : 'FEayzgNGGBQ',
      youtubeUrl: 'https://www.youtube.com/watch?v=FEayzgNGGBQ',
      pasos     : [
        'Verifica que el entorno sea seguro. Comprueba si la persona responde.',
        'Llama al 123 inmediatamente o pide que alguien lo haga.',
        'Inclina la cabeza y levanta el mentón para abrir la vía aérea.',
        'Coloca las manos entrelazadas en el centro del pecho y comprime fuerte y rápido (100–120/min, profundidad 5–6 cm).',
        'Realiza 30 compresiones por 2 respiraciones boca a boca.',
        'Continúa hasta que llegue la ambulancia o el paciente respire.',
      ],
      nota: 'Si no sabes RCP con ventilación, haz solo compresiones. ¡No pares!',
    ),
    GuiaPA(
      titulo    : 'Ahogamiento / Asfixia',
      icono     : Icons.air,
      color     : Color(0xFF1565C0),
      videoId   : 'lsrrkUnf_JM',
      youtubeUrl: 'https://www.youtube.com/watch?v=lsrrkUnf_JM',
      pasos     : [
        'Si el paciente puede toser, anímalo a seguir tosiendo.',
        'Si no puede respirar, aplica 5 golpes en la espalda entre los omóplatos.',
        'Alterna con 5 compresiones abdominales (maniobra de Heimlich).',
        'Si pierde el conocimiento, inicia RCP y llama al 123.',
        'Para ahogamiento en agua: sácalo solo si es seguro para ti, luego inicia RCP.',
      ],
      nota: 'En bebés menores de 1 año: golpes en la espalda + presiones en el pecho. Nunca Heimlich.',
    ),
    GuiaPA(
      titulo    : 'Hemorragias',
      icono     : Icons.water_drop,
      color     : Color(0xFFC62828),
      videoId   : '0rG6XVyPoC0',
      youtubeUrl: 'https://www.youtube.com/watch?v=0rG6XVyPoC0',
      pasos     : [
        'Usa guantes si dispones de ellos para evitar contagios.',
        'Aplica presión directa con tela limpia o gasa sobre la herida.',
        'No retires el objeto si está incrustado; estabilízalo sin presionar.',
        'Eleva el miembro afectado por encima del nivel del corazón.',
        'Mantén la presión al menos 10 minutos sin levantar el apósito.',
        'Si la tela se empapa, añade más encima sin retirar la primera.',
      ],
      nota: 'Si el sangrado es en el cuello, presiona suavemente solo un lado. Nunca comprimas ambos lados.',
    ),
    GuiaPA(
      titulo    : 'Quemaduras',
      icono     : Icons.local_fire_department,
      color     : Color(0xFFE65100),
      videoId   : '29sJOBH_3mI',
      youtubeUrl: 'https://www.youtube.com/watch?v=29sJOBH_3mI',
      pasos     : [
        'Aleja al paciente de la fuente de calor y asegura el entorno.',
        'Retira ropa y accesorios cerca de la quemadura (salvo si están pegados).',
        'Enfría con agua fría (no helada) durante 15–20 minutos.',
        'Cubre con gasa estéril o tela limpia húmeda.',
        'No apliques pasta dental, mantequilla, aceite ni cremas.',
        'Para quemaduras extensas (>10% cuerpo) o en cara/manos: 123 urgente.',
      ],
      nota: 'Nunca revientes las ampollas; pueden infectarse. En quemaduras eléctricas, no toques al paciente sin cortar la fuente de electricidad.',
    ),
    GuiaPA(
      titulo    : 'Convulsiones',
      icono     : Icons.bolt,
      color     : Color(0xFF6A1B9A),
      videoId   : '8TK3N3ZT_TQ',
      youtubeUrl: 'https://www.youtube.com/watch?v=8TK3N3ZT_TQ',
      pasos     : [
        'Mantén la calma. Cronometra la duración de la convulsión.',
        'Aleja objetos peligrosos del entorno inmediato.',
        'Coloca algo suave bajo la cabeza del paciente.',
        'Nunca sujetes al paciente ni introduces nada en su boca.',
        'Tras la convulsión, colócalo en posición lateral de seguridad.',
        'Llama al 123 si dura más de 5 min, si es la primera vez, o si no recupera la consciencia.',
      ],
      nota: 'Si el paciente es diabético o embarazada, llama al 123 siempre.',
    ),
    GuiaPA(
      titulo    : 'Accidente de tránsito',
      icono     : Icons.car_crash,
      color     : Color(0xFFD32F2F),
      videoId   : '9m7E5bg1L5o',
      youtubeUrl: 'https://www.youtube.com/watch?v=9m7E5bg1L5o',
      pasos     : [
        'Señaliza el lugar con triángulos o luces de emergencia.',
        'Llama al 123 y al 112 (bomberos si hay atrapados).',
        'No muevas al paciente a menos que haya riesgo de incendio o explosión.',
        'Habla con el paciente para mantenerlo consciente.',
        'Controla hemorragias visibles con presión directa.',
        'Si no respira, inicia RCP sin mover el cuello bruscamente.',
      ],
      nota: 'No quites el casco a un motociclista a menos que no puedas iniciar RCP.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller : scrollController,
      padding    : const EdgeInsets.all(16),
      itemCount  : _guias.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final g = _guias[i];
        return GestureDetector(
          onTap: () => Navigator.push(context,
            MaterialPageRoute(
              builder: (_) => GuiaPaDetailScreen(guia: g))),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color       : const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color       : g.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(g.icono, color: g.color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.titulo,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize  : 14)),
                  if (g.youtubeUrl != null)
                    Row(children: const [
                      Icon(Icons.play_circle_outline,
                        color: Colors.red, size: 13),
                      SizedBox(width: 4),
                      Text('Video disponible',
                        style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 11,
                          color: Colors.red)),
                    ]),
                ],
              )),
              Icon(Icons.chevron_right,
                color: AppColors.textSecondary),
            ]),
          ),
        );
      },
    );
  }
}
