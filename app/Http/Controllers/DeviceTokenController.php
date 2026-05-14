<?php

namespace App\Http\Controllers;

use App\Models\DeviceToken;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class DeviceTokenController extends Controller
{
    // Registra o actualiza el token FCM del dispositivo del usuario autenticado
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'token'      => 'required|string|max:255',
            'plataforma' => 'required|in:android,ios',
        ]);

        $user = $request->user();

        // Upsert: si el token ya existe lo activa, si no lo crea
        $deviceToken = DeviceToken::updateOrCreate(
            [
                'tokenable_type' => get_class($user),
                'tokenable_id'   => $user->id,
                'token'          => $validated['token'],
            ],
            [
                'plataforma' => $validated['plataforma'],
                'activo'     => true,
            ]
        );

        return response()->json($deviceToken, 201);
    }

    // Desactiva un token (logout del dispositivo sin revocar sesion)
    public function destroy(Request $request, string $token): JsonResponse
    {
        $user = $request->user();

        DeviceToken::where('tokenable_type', get_class($user))
            ->where('tokenable_id', $user->id)
            ->where('token', $token)
            ->update(['activo' => false]);

        return response()->json(['message' => 'Token de dispositivo desactivado']);
    }
}
