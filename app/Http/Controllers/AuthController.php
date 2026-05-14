<?php

namespace App\Http\Controllers;

use App\Http\Resources\UsuarioResource;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function register(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nombre_usuario'      => 'required|string|max:100',
            'apellidos_usuario'   => 'required|string|max:150',
            'username_usuario'    => 'required|string|max:50|unique:usuarios,username_usuario',
            'email_usuario'       => 'required|email|max:100|unique:usuarios,email_usuario',
            'password_usuario'    => 'required|string|min:8|confirmed',
            'tipo_doc_usuario'    => 'required|in:CC,TI,CE,PA',
            'num_doc_usuario'     => 'required|string|max:20|unique:usuarios,num_doc_usuario',
            'telefono_usuario'    => 'required|string|max:15',
            'tipo_sangre_usuario' => 'required|in:A+,A-,B+,B-,AB+,AB-,O+,O-',
            'foto_url_usuario'    => 'nullable|string|max:255',
        ]);

        $validated['password_usuario'] = Hash::make($validated['password_usuario']);
        $validated['rol_usuario'] = 'usuario';

        $usuario = Usuario::create($validated);
        $token   = $usuario->createToken('auth_token')->plainTextToken;

        return response()->json([
            'usuario' => new UsuarioResource($usuario),
            'token'   => $token,
            'tipo'    => 'Bearer',
        ], 201);
    }

    public function login(Request $request): JsonResponse
    {
        $request->validate([
            'email_usuario'    => 'required|email',
            'password_usuario' => 'required|string',
        ]);

        $usuario = Usuario::where('email_usuario', $request->email_usuario)->first();

        if (!$usuario || !Hash::check($request->password_usuario, $usuario->password_usuario)) {
            throw ValidationException::withMessages([
                'email_usuario' => ['Las credenciales son incorrectas.'],
            ]);
        }

        $usuario->tokens()->where('name', $request->device_name ?? 'auth_token')->delete();
        $token = $usuario->createToken($request->device_name ?? 'auth_token')->plainTextToken;

        return response()->json([
            'usuario' => new UsuarioResource($usuario->load(['coberturaSalud', 'contactosEmergencia'])),
            'token'   => $token,
            'tipo'    => 'Bearer',
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $token = $request->user()->currentAccessToken();
        // currentAccessToken() puede ser null en tests (actingAs no llama withAccessToken)
        if ($token !== null && method_exists($token, 'delete')) {
            $token->delete();
        }
        return response()->json(['message' => 'Sesion cerrada correctamente']);
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(new UsuarioResource(
            $request->user()->load(['coberturaSalud', 'contactosEmergencia', 'historialMedico'])
        ));
    }
}
