<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AmbulanciaSeeder extends Seeder
{
    public function run(): void
    {
        // tipo_id 1 = SVB, tipo_id 2 = SVA  (creados por TipoAmbulanciaSeeder)
        // estacion_id 1 = Estacion Central   (creada por EstacionSeeder)
        $ambulancias = [
            [
                'tipo_id'               => 1,
                'estacion_id'           => 1,
                'placa_ambulancia'      => 'AMB-001',
                'nombre_ambulancia'     => 'Ambulancia Vitalis 1',
                'estado_ambulancia'     => 'disponible',
                'gps_activo_ambulancia' => true,
                'created_at'            => now(),
                'updated_at'            => now(),
            ],
            [
                'tipo_id'               => 2,
                'estacion_id'           => 2,
                'placa_ambulancia'      => 'AMB-002',
                'nombre_ambulancia'     => 'Ambulancia Vitalis 2',
                'estado_ambulancia'     => 'disponible',
                'gps_activo_ambulancia' => true,
                'created_at'            => now(),
                'updated_at'            => now(),
            ],
            [
                'tipo_id'               => 1,
                'estacion_id'           => 3,
                'placa_ambulancia'      => 'AMB-003',
                'nombre_ambulancia'     => 'Ambulancia Vitalis 3',
                'estado_ambulancia'     => 'disponible',
                'gps_activo_ambulancia' => false,
                'created_at'            => now(),
                'updated_at'            => now(),
            ],
        ];

        DB::table('ambulancias')->insertOrIgnore($ambulancias);

        $this->command->info('✓ 3 ambulancias de prueba insertadas (AMB-001, AMB-002, AMB-003)');
    }
}
