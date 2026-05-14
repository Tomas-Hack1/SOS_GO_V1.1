<?php

namespace Tests\Feature;

use App\Models\Usuario;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    private array $usuarioBase = [
        'nombre_usuario'           => 'Juan',
        'apellidos_usuario'        => 'Perez',
        'username_usuario'         => 'jperez',
        'email_usuario'            => 'juan@test.com',
        'password_usuario'         => 'secreto123',
        'password_usuario_confirmation' => 'secreto123',
        'tipo_doc_usuario'         => 'CC',
        'num_doc_usuario'          => '12345678',
        'telefono_usuario'         => '3001234567',
        'tipo_sangre_usuario'      => 'O+',
    ];

    public function test_usuario_puede_registrarse(): void
    {
        $response = $this->postJson('/api/auth/register', $this->usuarioBase);

        $response->assertStatus(201)
                 ->assertJsonStructure(['usuario', 'token', 'tipo']);

        $this->assertDatabaseHas('usuarios', ['email_usuario' => 'juan@test.com']);
    }

    public function test_register_falla_con_email_duplicado(): void
    {
        $this->postJson('/api/auth/register', $this->usuarioBase);
        $response = $this->postJson('/api/auth/register', $this->usuarioBase);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['email_usuario']);
    }

    public function test_usuario_puede_hacer_login(): void
    {
        Usuario::create([
            ...$this->usuarioBase,
            'password_usuario' => Hash::make('secreto123'),
            'rol_usuario'      => 'usuario',
        ]);

        $response = $this->postJson('/api/auth/login', [
            'email_usuario'    => 'juan@test.com',
            'password_usuario' => 'secreto123',
        ]);

        $response->assertStatus(200)
                 ->assertJsonStructure(['usuario', 'token', 'tipo']);
    }

    public function test_login_falla_con_credenciales_incorrectas(): void
    {
        $response = $this->postJson('/api/auth/login', [
            'email_usuario'    => 'noexiste@test.com',
            'password_usuario' => 'wrongpass',
        ]);

        $response->assertStatus(422);
    }

    public function test_usuario_autenticado_puede_ver_su_perfil(): void
    {
        $usuario = Usuario::create([
            ...$this->usuarioBase,
            'password_usuario' => Hash::make('secreto123'),
            'rol_usuario'      => 'usuario',
        ]);

        $response = $this->actingAs($usuario, 'sanctum')
                         ->getJson('/api/auth/me');

        $response->assertStatus(200)
                 ->assertJsonPath('email', 'juan@test.com');
    }

    public function test_usuario_autenticado_puede_cerrar_sesion(): void
    {
        $usuario = Usuario::create([
            ...$this->usuarioBase,
            'password_usuario' => Hash::make('secreto123'),
            'rol_usuario'      => 'usuario',
        ]);

        $response = $this->actingAs($usuario, 'sanctum')
                         ->postJson('/api/auth/logout');

        $response->assertStatus(200)
                 ->assertJsonPath('message', 'Sesion cerrada correctamente');
    }

    public function test_rutas_protegidas_requieren_autenticacion(): void
    {
        $this->getJson('/api/auth/me')->assertStatus(401);
        $this->getJson('/api/solicitudes')->assertStatus(401);
        $this->getJson('/api/usuarios')->assertStatus(401);
    }
}
