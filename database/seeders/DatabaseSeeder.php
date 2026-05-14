<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            TipoAmbulanciaSeeder::class,   // 1. tipos primero
            TipoEmergenciaSeeder::class,
            EstacionSeeder::class,         // 2. estaciones antes de ambulancias
            AmbulanciaSeeder::class,       // 3. ambulancias (depende de tipo + estacion)
            GuiaApSeeder::class,
            UsuarioSeeder::class,
            ParamedicoSeeder::class,       // 4. paramedicos al final (asigna turno)
        ]);
    }
}
