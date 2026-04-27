<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            TipoAmbulanciaSeeder::class,
            TipoEmergenciaSeeder::class,
            EstacionSeeder::class,
            GuiaApSeeder::class,
            UsuarioSeeder::class,
            ParamedicoSeeder::class,
        ]);
    }
}
