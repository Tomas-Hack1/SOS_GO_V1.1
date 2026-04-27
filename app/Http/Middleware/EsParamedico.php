<?php

namespace App\Http\Middleware;

use App\Models\Paramedico;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EsParamedico
{
    public function handle(Request $request, Closure $next): Response
    {
        if (!($request->user() instanceof Paramedico)) {
            return response()->json(['message' => 'Acceso restringido a paramedicos'], 403);
        }

        return $next($request);
    }
}
