<?php

namespace App\Http\Controllers;

use App\Http\Resources\UsuarioResource;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Hash;

class UsuarioController extends Controller
{
    public function index(): JsonResponse
    {
        $usuarios = Usuario::with(['coberturaSalud', 'contactosEmergencia'])->get();
        return response()->json(UsuarioResource::collection($usuarios));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nombre_usuario'      => 'required|string|max:100',
            'apellidos_usuario'   => 'required|string|max:150',
            'username_usuario'    => 'required|string|max:50|unique:usuarios,username_usuario',
            'email_usuario'       => 'required|email|max:100|unique:usuarios,email_usuario',
            'password_usuario'    => 'required|string|min:8',
            'tipo_doc_usuario'    => 'required|in:CC,TI,CE,PA',
            'num_doc_usuario'     => 'required|string|max:20|unique:usuarios,num_doc_usuario',
            'telefono_usuario'    => 'required|string|max:15',
            'tipo_sangre_usuario' => 'required|in:A+,A-,B+,B-,AB+,AB-,O+,O-',
            'foto_url_usuario'    => 'nullable|string|max:255',
            'rol_usuario'         => 'in:usuario,paramedico',
        ]);

        $validated['password_usuario'] = Hash::make($validated['password_usuario']);
        $usuario = Usuario::create($validated);

        return response()->json(new UsuarioResource($usuario), 201);
    }

    public function show(Request $request, Usuario $usuario): JsonResponse
    {
        $this->authorize('view', $usuario);

        return response()->json(new UsuarioResource($usuario->load([
            'coberturaSalud', 'contactosEmergencia', 'historialMedico', 'solicitudes.tipoEmergencia',
        ])));
    }

    public function update(Request $request, Usuario $usuario): JsonResponse
    {
        $validated = $request->validate([
            'nombre_usuario'      => 'sometimes|string|max:100',
            'apellidos_usuario'   => 'sometimes|string|max:150',
            'username_usuario'    => 'sometimes|string|max:50|unique:usuarios,username_usuario,' . $usuario->id,
            'email_usuario'       => 'sometimes|email|max:100|unique:usuarios,email_usuario,' . $usuario->id,
            'password_usuario'    => 'sometimes|string|min:8',
            'tipo_doc_usuario'    => 'sometimes|in:CC,TI,CE,PA',
            'num_doc_usuario'     => 'sometimes|string|max:20|unique:usuarios,num_doc_usuario,' . $usuario->id,
            'telefono_usuario'    => 'sometimes|string|max:15',
            'tipo_sangre_usuario' => 'sometimes|in:A+,A-,B+,B-,AB+,AB-,O+,O-',
            'foto_url_usuario'    => 'nullable|string|max:255',
            'rol_usuario'         => 'sometimes|in:usuario,paramedico',
        ]);

        if (isset($validated['password_usuario'])) {
            $validated['password_usuario'] = Hash::make($validated['password_usuario']);
        }

        $usuario->update($validated);
        return response()->json(new UsuarioResource($usuario));
    }

    public function destroy(Request $request, Usuario $usuario): JsonResponse
    {
        $this->authorize('delete', $usuario);
        $usuario->delete();
        return response()->json(['message' => 'Usuario eliminado correctamente']);
    }

    public function perfil(Request $request, Usuario $usuario): JsonResponse
    {
        $this->authorize('view', $usuario);
        return response()->json(new UsuarioResource($usuario->load([
            'coberturaSalud', 'contactosEmergencia', 'historialMedico',
        ])));
    }
}
