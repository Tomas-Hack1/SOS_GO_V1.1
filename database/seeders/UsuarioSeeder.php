<?php

namespace Database\Seeders;

use App\Models\CoberturaSalud;
use App\Models\ContactoEmergencia;
use App\Models\Usuario;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UsuarioSeeder extends Seeder
{
    public function run(): void
    {
        $usuarios = [
            [
                'nombre_usuario'      => 'Carlos',
                'apellidos_usuario'   => 'Gomez Perez',
                'username_usuario'    => 'cgomez',
                'email_usuario'       => 'carlos@sosgo.test',
                'password_usuario'    => Hash::make('password123'),
                'tipo_doc_usuario'    => 'CC',
                'num_doc_usuario'     => '10012345678',
                'telefono_usuario'    => '3001234567',
                'tipo_sangre_usuario' => 'O+',
                'rol_usuario'         => 'usuario',
            ],
            [
                'nombre_usuario'      => 'Maria',
                'apellidos_usuario'   => 'Lopez Torres',
                'username_usuario'    => 'mlopez',
                'email_usuario'       => 'maria@sosgo.test',
                'password_usuario'    => Hash::make('password123'),
                'tipo_doc_usuario'    => 'CC',
                'num_doc_usuario'     => '20098765432',
                'telefono_usuario'    => '3109876543',
                'tipo_sangre_usuario' => 'A+',
                'rol_usuario'         => 'usuario',
            ],
            [
                'nombre_usuario'      => 'Pedro',
                'apellidos_usuario'   => 'Ramirez Diaz',
                'username_usuario'    => 'pramirez',
                'email_usuario'       => 'pedro@sosgo.test',
                'password_usuario'    => Hash::make('password123'),
                'tipo_doc_usuario'    => 'TI',
                'num_doc_usuario'     => '30011223344',
                'telefono_usuario'    => '3152345678',
                'tipo_sangre_usuario' => 'B-',
                'rol_usuario'         => 'usuario',
            ],
        ];

        foreach ($usuarios as $data) {
            $usuario = Usuario::updateOrCreate(
                ['username_usuario' => $data['username_usuario']],
                $data
            );

            // Contacto de emergencia
            ContactoEmergencia::create([
                'usuario_id'        => $usuario->id,
                'nombre_contacto'   => 'Familiar de ' . $usuario->nombre_usuario,
                'telefono_contacto' => '301' . rand(1000000, 9999999),
                'relacion_contacto' => 'familiar',
            ]);

            // Cobertura de salud
            CoberturaSalud::create([
                'usuario_id'               => $usuario->id,
                'eps_cobertura'            => 'Sura EPS',
                'regimen_cobertura'        => 'contributivo',
                'soat_vigente_cobertura'   => true,
                'donante_organos_cobertura' => false,
                'fecha_inicio_cobertura'   => now()->subYear(),
                'fecha_fin_cobertura'      => now()->addYear(),
            ]);
        }
    }
}
