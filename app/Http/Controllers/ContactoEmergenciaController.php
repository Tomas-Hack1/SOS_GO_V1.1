<?php

namespace App\Http\Controllers;

use App\Http\Resources\ContactoEmergenciaResource;
use App\Models\ContactoEmergencia;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class ContactoEmergenciaController extends Controller
{
    public function porUsuario(int $idUsuario): JsonResponse
    {
        return response()->json(ContactoEmergenciaResource::collection(
            ContactoEmergencia::where('usuario_id', $idUsuario)->get()
        ));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'usuario_id'        => 'required|exists:usuarios,id',
            'nombre_contacto'   => 'required|string|max:150',
            'telefono_contacto' => 'required|string|max:15',
            'relacion_contacto' => 'nullable|string|max:50',
        ]);

        $contacto = ContactoEmergencia::create($validated);
        return response()->json(new ContactoEmergenciaResource($contacto), 201);
    }

    public function show(ContactoEmergencia $contactoEmergencia): JsonResponse
    {
        return response()->json(new ContactoEmergenciaResource($contactoEmergencia));
    }

    public function update(Request $request, ContactoEmergencia $contactoEmergencia): JsonResponse
    {
        $this->authorize('modify', $contactoEmergencia);

        $validated = $request->validate([
            'nombre_contacto'   => 'sometimes|string|max:150',
            'telefono_contacto' => 'sometimes|string|max:15',
            'relacion_contacto' => 'nullable|string|max:50',
        ]);

        $contactoEmergencia->update($validated);
        return response()->json(new ContactoEmergenciaResource($contactoEmergencia));
    }

    public function destroy(Request $request, ContactoEmergencia $contactoEmergencia): JsonResponse
    {
        $this->authorize('modify', $contactoEmergencia);
        $contactoEmergencia->delete();
        return response()->json(['message' => 'Contacto de emergencia eliminado correctamente']);
    }
}
