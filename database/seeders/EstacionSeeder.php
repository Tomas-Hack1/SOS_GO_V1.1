<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class EstacionSeeder extends Seeder
{
    public function run(): void
    {
        $estaciones = [
            [
                'nombre_estacion'    => 'Estacion Central',
                'direccion_estacion' => 'Calle 26 # 51-53',
                'ciudad_estacion'    => 'Bogota',
                'lat_estacion'       => 4.6482700,
                'lng_estacion'       => -74.1002300,
            ],
            [
                'nombre_estacion'    => 'Estacion Norte',
                'direccion_estacion' => 'Carrera 15 # 127-45',
                'ciudad_estacion'    => 'Bogota',
                'lat_estacion'       => 4.7030800,
                'lng_estacion'       => -74.0495200,
            ],
            [
                'nombre_estacion'    => 'Estacion Sur',
                'direccion_estacion' => 'Avenida Primero de Mayo # 35-12',
                'ciudad_estacion'    => 'Bogota',
                'lat_estacion'       => 4.5887200,
                'lng_estacion'       => -74.1346500,
            ],
            [
                'nombre_estacion'    => 'Estacion Occidente',
                'direccion_estacion' => 'Calle 13 # 82-30',
                'ciudad_estacion'    => 'Bogota',
                'lat_estacion'       => 4.6559300,
                'lng_estacion'       => -74.1298700,
            ],
            [
                'nombre_estacion'    => 'Estacion Oriente',
                'direccion_estacion' => 'Carrera 7 # 43-15',
                'ciudad_estacion'    => 'Bogota',
                'lat_estacion'       => 4.6363400,
                'lng_estacion'       => -74.0652100,
            ],
        ];

        DB::table('estaciones')->insertOrIgnore($estaciones);
    }
}
