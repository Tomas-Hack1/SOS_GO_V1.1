<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class GuiaApSeeder extends Seeder
{
    public function run(): void
    {
        // Obtener IDs de tipos de emergencia
        $paroCardio = DB::table('tipos_emergencia')
            ->where('nombre_tipo_emergencia', 'Paro Cardiorrespiratorio')->value('id');

        $dificultadResp = DB::table('tipos_emergencia')
            ->where('nombre_tipo_emergencia', 'Dificultad Respiratoria')->value('id');

        $trauma = DB::table('tipos_emergencia')
            ->where('nombre_tipo_emergencia', 'Trauma Grave')->value('id');

        // Guia: Paro Cardiorrespiratorio
        if ($paroCardio) {
            $guiasParoCardio = [
                [
                    'tipo_emergencia_id' => $paroCardio,
                    'paso_guia'          => 1,
                    'instruccion_guia'   => 'Verifica que la escena sea segura. Llama al numero de emergencias.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $paroCardio,
                    'paso_guia'          => 2,
                    'instruccion_guia'   => 'Comprueba si la persona responde: sacude suavemente sus hombros y pregunta en voz alta "Esta bien?".',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $paroCardio,
                    'paso_guia'          => 3,
                    'instruccion_guia'   => 'Si no responde ni respira, coloca al paciente boca arriba sobre una superficie firme.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $paroCardio,
                    'paso_guia'          => 4,
                    'instruccion_guia'   => 'Inicia compresiones toracicas: entrelaza las manos en el centro del pecho y comprime fuerte y rapido (100-120 por minuto), al menos 5 cm de profundidad.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $paroCardio,
                    'paso_guia'          => 5,
                    'instruccion_guia'   => 'Cada 30 compresiones, da 2 respiraciones de rescate: inclina la cabeza, levanta el menton, sella la boca y sopla hasta ver el pecho elevarse.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $paroCardio,
                    'paso_guia'          => 6,
                    'instruccion_guia'   => 'Continua el ciclo 30:2 sin interrupciones hasta que llegue la ambulancia o la persona muestre signos de vida.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
            ];
            DB::table('guia_ap')->insertOrIgnore($guiasParoCardio);
        }

        // Guia: Dificultad Respiratoria
        if ($dificultadResp) {
            $guiasDificultadResp = [
                [
                    'tipo_emergencia_id' => $dificultadResp,
                    'paso_guia'          => 1,
                    'instruccion_guia'   => 'Mantén a la persona sentada o semiincorporada, nunca acostada boca arriba.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $dificultadResp,
                    'paso_guia'          => 2,
                    'instruccion_guia'   => 'Afloja ropa ajustada en cuello y pecho para facilitar la respiracion.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $dificultadResp,
                    'paso_guia'          => 3,
                    'instruccion_guia'   => 'Si tiene inhalador recetado, ayudala a usarlo segun indicaciones medicas.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $dificultadResp,
                    'paso_guia'          => 4,
                    'instruccion_guia'   => 'Habla con calma para reducir la ansiedad. No dejes a la persona sola.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $dificultadResp,
                    'paso_guia'          => 5,
                    'instruccion_guia'   => 'Si la persona pierde el conocimiento y deja de respirar, inicia RCP inmediatamente.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
            ];
            DB::table('guia_ap')->insertOrIgnore($guiasDificultadResp);
        }

        // Guia: Trauma Grave
        if ($trauma) {
            $guiasTrauma = [
                [
                    'tipo_emergencia_id' => $trauma,
                    'paso_guia'          => 1,
                    'instruccion_guia'   => 'No muevas al paciente si sospechas lesion en columna, a menos que haya peligro inminente.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $trauma,
                    'paso_guia'          => 2,
                    'instruccion_guia'   => 'Controla las hemorragias aplicando presion directa con tela limpia sobre la herida. Mantén la presion constante.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $trauma,
                    'paso_guia'          => 3,
                    'instruccion_guia'   => 'Si hay fractura visible, inmoviliza el miembro afectado con un entablillado improvisado sin intentar acomodar el hueso.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $trauma,
                    'paso_guia'          => 4,
                    'instruccion_guia'   => 'Cubre al paciente con una manta para evitar hipotermia. Monitorea signos vitales constantemente.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
                [
                    'tipo_emergencia_id' => $trauma,
                    'paso_guia'          => 5,
                    'instruccion_guia'   => 'No retires ningun objeto incrustado en el cuerpo. Estabilizalo para evitar movimiento hasta que llegue la ambulancia.',
                    'imagen_url_guia'    => null,
                    'video_url_guia'     => null,
                ],
            ];
            DB::table('guia_ap')->insertOrIgnore($guiasTrauma);
        }
    }
}
