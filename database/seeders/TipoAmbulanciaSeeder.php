<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class TipoAmbulanciaSeeder extends Seeder
{
    public function run(): void
    {
        $tipos = [
            [
                'nombre_tipo_ambulancia'      => 'Soporte Vital Basico',
                'sigla_tipo_ambulancia'       => 'SVB',
                'descripcion_tipo_ambulancia' => 'Atencion prehospitalaria basica, traslados no criticos.',
            ],
            [
                'nombre_tipo_ambulancia'      => 'Soporte Vital Avanzado',
                'sigla_tipo_ambulancia'       => 'SVA',
                'descripcion_tipo_ambulancia' => 'Atencion con medico a bordo, equipada con desfibrilador y medicamentos avanzados.',
            ],
            [
                'nombre_tipo_ambulancia'      => 'Transporte Asistido Basico',
                'sigla_tipo_ambulancia'       => 'TAB',
                'descripcion_tipo_ambulancia' => 'Traslado de pacientes que requieren supervision minima.',
            ],
            [
                'nombre_tipo_ambulancia'      => 'Unidad de Cuidados Intensivos Movil',
                'sigla_tipo_ambulancia'       => 'UCIM',
                'descripcion_tipo_ambulancia' => 'Ambulancia equipada como UCI para pacientes criticos.',
            ],
            [
                'nombre_tipo_ambulancia'      => 'Ambulancia Neonatal',
                'sigla_tipo_ambulancia'       => 'NEO',
                'descripcion_tipo_ambulancia' => 'Equipada con incubadora de transporte para neonatos.',
            ],
        ];

        DB::table('tipos_ambulancia')->insertOrIgnore($tipos);
    }
}
