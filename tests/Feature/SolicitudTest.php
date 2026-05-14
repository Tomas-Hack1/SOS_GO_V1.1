<?php

namespace Tests\Feature;

use App\Models\Estacion;
use App\Models\Solicitud;
use App\Models\TipoAmbulancia;
use App\Models\TipoEmergencia;
use App\Models\Usuario;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class SolicitudTest extends TestCase
{
    use RefreshDatabase;

    private function crearUsuario(): Usuario
    {
        return Usuario::create([
            'nombre_usuario'      => 'Ana',
            'apellidos_usuario'   => 'Lopez',
            'username_usuario'    => 'alopez',
            'email_usuario'       => 'ana@test.com',
            'password_usuario'    => Hash::make('secreto123'),
            'tipo_doc_usuario'    => 'CC',
            'num_doc_usuario'     => '98765432',
            'telefono_usuario'    => '3109876543',
            'tipo_sangre_usuario' => 'A+',
            'rol_usuario'         => 'usuario',
        ]);
    }

    private function crearTipoEmergencia(): TipoEmergencia
    {
        return TipoEmergencia::create([
            'nombre_tipo_emergencia'    => 'Paro Cardiaco',
            'prioridad_tipo_emergencia' => 1,
        ]);
    }

    public function test_usuario_puede_crear_solicitud(): void
    {
        $usuario       = $this->crearUsuario();
        $tipoEmergencia = $this->crearTipoEmergencia();

        $response = $this->actingAs($usuario, 'sanctum')
            ->postJson('/api/solicitudes', [
                'usuario_id'         => $usuario->id,
                'tipo_emergencia_id' => $tipoEmergencia->id,
                'lat_solicitud'      => 4.648,
                'lng_solicitud'      => -74.100,
            ]);

        $response->assertStatus(201)
                 ->assertJsonStructure(['id', 'lat', 'lng', 'estado_actual', 'tipo_emergencia']);

        $this->assertDatabaseHas('solicitudes', ['usuario_id' => $usuario->id]);
        $this->assertDatabaseHas('historial_estados', ['estado_historial' => 'pendiente']);
    }

    public function test_usuario_solo_ve_sus_propias_solicitudes(): void
    {
        $usuario1 = $this->crearUsuario();
        $usuario2 = Usuario::create([
            'nombre_usuario'      => 'Pedro',
            'apellidos_usuario'   => 'Gomez',
            'username_usuario'    => 'pgomez',
            'email_usuario'       => 'pedro@test.com',
            'password_usuario'    => Hash::make('secreto123'),
            'tipo_doc_usuario'    => 'CC',
            'num_doc_usuario'     => '11111111',
            'telefono_usuario'    => '3111111111',
            'tipo_sangre_usuario' => 'B+',
            'rol_usuario'         => 'usuario',
        ]);

        $tipoEmergencia = $this->crearTipoEmergencia();

        $solicitud = Solicitud::create([
            'usuario_id'          => $usuario2->id,
            'tipo_emergencia_id'  => $tipoEmergencia->id,
            'lat_solicitud'       => 4.648,
            'lng_solicitud'       => -74.100,
            'fecha_hora_solicitud' => now(),
        ]);

        // usuario1 no puede ver la solicitud de usuario2
        $this->actingAs($usuario1, 'sanctum')
             ->getJson("/api/solicitudes/{$solicitud->id}")
             ->assertStatus(403);
    }

    public function test_solicitud_crea_historial_estado_pendiente(): void
    {
        $usuario        = $this->crearUsuario();
        $tipoEmergencia = $this->crearTipoEmergencia();

        $response = $this->actingAs($usuario, 'sanctum')
            ->postJson('/api/solicitudes', [
                'usuario_id'         => $usuario->id,
                'tipo_emergencia_id' => $tipoEmergencia->id,
                'lat_solicitud'      => 4.648,
                'lng_solicitud'      => -74.100,
            ]);

        $idSolicitud = $response->json('id');

        $this->assertDatabaseHas('historial_estados', [
            'solicitud_id'    => $idSolicitud,
            'estado_historial' => 'pendiente',
        ]);
    }

    public function test_usuario_no_autenticado_no_puede_crear_solicitud(): void
    {
        $this->postJson('/api/solicitudes', [])->assertStatus(401);
    }

    public function test_solicitud_valida_coordenadas(): void
    {
        $usuario        = $this->crearUsuario();
        $tipoEmergencia = $this->crearTipoEmergencia();

        $this->actingAs($usuario, 'sanctum')
            ->postJson('/api/solicitudes', [
                'usuario_id'         => $usuario->id,
                'tipo_emergencia_id' => $tipoEmergencia->id,
                'lat_solicitud'      => 999,  // invalido
                'lng_solicitud'      => 999,  // invalido
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['lat_solicitud', 'lng_solicitud']);
    }

    public function test_listado_solicitudes_esta_paginado(): void
    {
        $usuario = $this->crearUsuario();

        $this->actingAs($usuario, 'sanctum')
             ->getJson('/api/solicitudes')
             ->assertStatus(200)
             ->assertJsonStructure(['data', 'meta', 'links']);
    }
}
