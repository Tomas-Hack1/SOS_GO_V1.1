<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class TipoEmergenciaSeeder extends Seeder
{
    public function run(): void
    {
        $tipos = [
            [
                'nombre_tipo_emergencia'      => 'Paro Cardiorrespiratorio',
                'descripcion_tipo_emergencia' => 'Cese de la actividad cardiaca y respiratoria. Requiere RCP inmediata.',
                'prioridad_tipo_emergencia'   => 1,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Accidente de Transito',
                'descripcion_tipo_emergencia' => 'Victimas de colision vehicular con posibles traumatismos.',
                'prioridad_tipo_emergencia'   => 1,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Dificultad Respiratoria',
                'descripcion_tipo_emergencia' => 'Paciente con obstruccion de via aerea o insuficiencia respiratoria.',
                'prioridad_tipo_emergencia'   => 1,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Evento Cerebrovascular',
                'descripcion_tipo_emergencia' => 'ACV isquemico o hemorragico. Cada minuto cuenta.',
                'prioridad_tipo_emergencia'   => 1,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Trauma Grave',
                'descripcion_tipo_emergencia' => 'Heridas graves, fracturas expuestas o hemorragias severas.',
                'prioridad_tipo_emergencia'   => 2,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Intoxicacion',
                'descripcion_tipo_emergencia' => 'Ingestion de sustancias toxicas, sobredosis o envenenamiento.',
                'prioridad_tipo_emergencia'   => 2,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Quemaduras',
                'descripcion_tipo_emergencia' => 'Quemaduras de segundo o tercer grado que cubren areas extensas.',
                'prioridad_tipo_emergencia'   => 2,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Parto de Emergencia',
                'descripcion_tipo_emergencia' => 'Trabajo de parto fuera de una institucion medica.',
                'prioridad_tipo_emergencia'   => 2,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Crisis Hipertensiva',
                'descripcion_tipo_emergencia' => 'Presion arterial extremadamente elevada con riesgo de dano organico.',
                'prioridad_tipo_emergencia'   => 3,
                'icono_url_tipo_emergencia'   => null,
            ],
            [
                'nombre_tipo_emergencia'      => 'Convulsiones',
                'descripcion_tipo_emergencia' => 'Episodio convulsivo prolongado o repetitivo.',
                'prioridad_tipo_emergencia'   => 3,
                'icono_url_tipo_emergencia'   => null,
            ],
        ];

        DB::table('tipos_emergencia')->insertOrIgnore($tipos);
    }
}
