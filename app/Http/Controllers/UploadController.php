<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class UploadController extends Controller
{
    // Sube la foto de perfil del usuario autenticado
    public function fotoPerfil(Request $request): JsonResponse
    {
        $request->validate([
            'foto' => 'required|image|mimes:jpg,jpeg,png,webp|max:3072', // max 3MB
        ]);

        $user  = $request->user();
        $campo = method_exists($user, 'getTable') ? $user->getTable() : 'usuarios';

        // Eliminar foto anterior si existe
        if ($user->foto_url_usuario || $user->foto_url_paramedico) {
            $fotoAnterior = $user->foto_url_usuario ?? $user->foto_url_paramedico;
            $rutaAnterior = str_replace('/storage/', '', $fotoAnterior);
            Storage::disk('public')->delete($rutaAnterior);
        }

        $extension = $request->file('foto')->extension();
        $nombre    = Str::uuid() . '.' . $extension;
        $ruta      = $request->file('foto')->storeAs("fotos/{$campo}", $nombre, 'public');
        $url       = '/storage/' . $ruta;

        // Actualizar campo correcto segun el tipo de usuario
        if (isset($user->foto_url_paramedico)) {
            $user->update(['foto_url_paramedico' => $url]);
        } else {
            $user->update(['foto_url_usuario' => $url]);
        }

        return response()->json(['foto_url' => $url]);
    }
}
