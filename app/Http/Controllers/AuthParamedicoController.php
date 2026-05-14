<?php

namespace App\Http\Controllers;

use App\Http\Resources\ParamedicoResource;
use App\Models\Paramedico;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthParamedicoController extends Controller
{
    public function login(Request $request): JsonResponse
    {
        $request->validate([
            'username_paramedico' => 'required|string',
            'password_paramedico' => 'required|string',
        ]);

        $paramedico = Paramedico::where('username_paramedico', $request->username_paramedico)->first();

        if (!$paramedico || !Hash::check($request->password_paramedico, $paramedico->password_paramedico)) {
            throw ValidationException::withMessages([
                'username_paramedico' => ['Las credenciales son incorrectas.'],
            ]);
        }

        $paramedico->tokens()->where('name', $request->device_name ?? 'paramedico_token')->delete();
        $token = $paramedico->createToken($request->device_name ?? 'paramedico_token')->plainTextToken;

        return response()->json([
            'paramedico' => new ParamedicoResource(
                $paramedico->load(['turnos' => fn($q) => $q->where('estado_turno', 'activo')->with('ambulancia')])
            ),
            'token' => $token,
            'tipo'  => 'Bearer',
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $token = $request->user()->currentAccessToken();
        if ($token !== null && method_exists($token, 'delete')) {
            $token->delete();
        }
        return response()->json(['message' => 'Sesion cerrada correctamente']);
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(new ParamedicoResource(
            $request->user()->load(['turnos' => fn($q) => $q->where('estado_turno', 'activo')->with('ambulancia.tipo')])
        ));
    }
}
