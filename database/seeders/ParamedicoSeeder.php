<?php

namespace Database\Seeders;

use App\Models\Ambulancia;
use App\Models\Paramedico;
use App\Models\Turno;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class ParamedicoSeeder extends Seeder
{
    public function run(): void
    {
        $paramedicos = [
            [
                'nombre_paramedico'      => 'Andres',
                'apellidos_paramedico'   => 'Moreno Silva',
                'username_paramedico'    => 'amoreno',
                'password_paramedico'    => Hash::make('password123'),
                'num_licencia_paramedico' => 'LIC-001-2024',
                'telefono_paramedico'    => '3201112233',
                'especialidad_paramedico' => 'Urgencias prehospitalarias',
            ],
            [
                'nombre_paramedico'      => 'Laura',
                'apellidos_paramedico'   => 'Vargas Ruiz',
                'username_paramedico'    => 'lvargas',
                'password_paramedico'    => Hash::make('password123'),
                'num_licencia_paramedico' => 'LIC-002-2024',
                'telefono_paramedico'    => '3204445566',
                'especialidad_paramedico' => 'Trauma y soporte vital avanzado',
            ],
            [
                'nombre_paramedico'      => 'Jorge',
                'apellidos_paramedico'   => 'Castro Leal',
                'username_paramedico'    => 'jcastro',
                'password_paramedico'    => Hash::make('password123'),
                'num_licencia_paramedico' => 'LIC-003-2024',
                'telefono_paramedico'    => '3207778899',
                'especialidad_paramedico' => 'Soporte vital basico',
            ],
        ];

        foreach ($paramedicos as $data) {
            Paramedico::updateOrCreate(
                ['username_paramedico' => $data['username_paramedico']],
                $data
            );
        }

        // Asignar turno activo al primer paramedico si hay ambulancias disponibles
        $ambulancia = Ambulancia::where('estado_ambulancia', 'disponible')->first();
        $paramedico = Paramedico::first();

        if ($ambulancia && $paramedico) {
            Turno::create([
                'paramedico_id'    => $paramedico->id,
                'ambulancia_id'    => $ambulancia->id,
                'hora_inicio_turno' => now(),
                'estado_turno'     => 'activo',
            ]);

            $ambulancia->update(['estado_ambulancia' => 'disponible']);
        }
    }
}
