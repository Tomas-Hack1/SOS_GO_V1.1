import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

class GuiaPA {
  final String       titulo;
  final IconData     icono;
  final Color        color;
  final List<String> pasos;
  final String?      nota;
  final String?      youtubeUrl;
  final String?      videoId;   // ID del video de YouTube para thumbnail

  const GuiaPA({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.pasos,
    this.nota,
    this.youtubeUrl,
    this.videoId,
  });

  String? get thumbnailUrl => videoId != null
      ? 'https://img.youtube.com/vi/$videoId/hqdefault.jpg'
      : null;
}

class GuiaPaDetailScreen extends StatelessWidget {
  final GuiaPA guia;
  const GuiaPaDetailScreen({super.key, required this.guia});

  Future<void> _abrirVideo() async {
    if (guia.youtubeUrl == null) return;
    final uri = Uri.parse(guia.youtubeUrl!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Fallback: abrir en el navegador
      final browser = Uri.parse(guia.youtubeUrl!);
      await launchUrl(browser, mode: LaunchMode.platformDefault);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: RichText(
          text: const TextSpan(children: [
            TextSpan(text: 'SOS',
              style: TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w900,
                fontSize: 20, color: Colors.white)),
            TextSpan(text: ' Go',
              style: TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w900,
                fontSize: 20, color: Color(0xFF76C442))),
          ]),
        ),
        leading: const BackButton(color: Colors.white),
        actions: const [
          Icon(Icons.notifications_none, color: Colors.white),
          SizedBox(width: 8),
          Icon(Icons.share, color: Colors.white),
          SizedBox(width: 8),
          Icon(Icons.search, color: Colors.white),
          SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Encabezado ─────────────────────────────────────────
            Container(
              padding   : const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color       : const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: guia.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(guia.icono, color: guia.color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(guia.titulo,
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                    fontSize: 16))),
              ]),
            ),
            const SizedBox(height: 16),

            // ── Video ──────────────────────────────────────────────
            GestureDetector(
              onTap: guia.youtubeUrl != null ? _abrirVideo : null,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 200,
                  child: Stack(fit: StackFit.expand, children: [
                    // Thumbnail real de YouTube (o fondo de color si no hay)
                    if (guia.thumbnailUrl != null)
                      CachedNetworkImage(
                        imageUrl  : guia.thumbnailUrl!,
                        fit       : BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: Colors.grey.shade900,
                          child: Center(child: Icon(guia.icono,
                            color: guia.color.withValues(alpha: 0.2),
                            size: 100))),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey.shade900,
                          child: Center(child: Icon(guia.icono,
                            color: guia.color.withValues(alpha: 0.2),
                            size: 100))),
                      )
                    else
                      Container(
                        color: Colors.grey.shade900,
                        child: Center(child: Icon(guia.icono,
                          color: guia.color.withValues(alpha: 0.2),
                          size: 100)),
                      ),

                    // Oscurecimiento sobre el thumbnail
                    Container(color: Colors.black.withValues(alpha: 0.40)),

                    // Botón play centrado
                    Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            color : Colors.red,
                            shape : BoxShape.circle,
                            boxShadow: [BoxShadow(
                              color: Colors.red.withValues(alpha: 0.5),
                              blurRadius: 20)],
                          ),
                          child: const Icon(Icons.play_arrow,
                            color: Colors.white, size: 38),
                        ),
                        const SizedBox(height: 10),
                        const Text('Ver video en YouTube',
                          style: TextStyle(
                            fontFamily: 'Poppins', color: Colors.white,
                            fontSize: 13, fontWeight: FontWeight.w600)),
                      ]),
                    ),

                    // Badge YouTube (esquina superior derecha)
                    Positioned(
                      top: 10, right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color       : Colors.red,
                          borderRadius: BorderRadius.circular(6)),
                        child: const Row(mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_circle_filled,
                              color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text('YouTube',
                              style: TextStyle(
                                fontFamily: 'Poppins', color: Colors.white,
                                fontSize: 11, fontWeight: FontWeight.w700)),
                          ]),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Pasos ──────────────────────────────────────────────
            Container(
              padding   : const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color       : const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.list_alt, color: guia.color, size: 20),
                    const SizedBox(width: 8),
                    const Text('Pasos a seguir',
                      style: TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                        fontSize: 14)),
                  ]),
                  const SizedBox(height: 14),
                  ...List.generate(guia.pasos.length, (i) {
                    final stepIcons = [
                      Icons.remove_red_eye_outlined,
                      Icons.record_voice_over_outlined,
                      Icons.pan_tool_outlined,
                      Icons.accessibility_new,
                      Icons.check_circle_outline,
                    ];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color      : guia.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Icon(
                                i < stepIcons.length
                                    ? stepIcons[i]
                                    : Icons.circle_outlined,
                                color: guia.color, size: 18),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('${i + 1}. ${guia.pasos[i]}',
                              style: const TextStyle(
                                fontFamily: 'Poppins', fontSize: 14,
                                height: 1.4)),
                          )),
                        ],
                      ),
                    );
                  }),
                  if (guia.nota != null) ...[
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.info_outline,
                        color: AppColors.warning, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(guia.nota!,
                        style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 12,
                          color: AppColors.textSecondary))),
                    ]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Botón SOS ──────────────────────────────────────────
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              icon : const Icon(Icons.airport_shuttle, size: 20),
              label: const Text('Pide tu ambulancia ahora',
                style: TextStyle(
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                  fontSize: 15)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF57C00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
