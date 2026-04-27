<?php

namespace App\Http\Controllers;

use App\Models\CodigoOtp;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;

class PasswordResetController extends Controller
{
    // Genera un codigo OTP de 6 digitos y lo envia por email
    public function solicitar(Request $request): JsonResponse
    {
        $request->validate([
            'email_usuario' => 'required|email|exists:usuarios,email_usuario',
        ]);

        // Invalida codigos anteriores para este email
        CodigoOtp::where('email', $request->email_usuario)
            ->where('usado', false)
            ->update(['usado' => true]);

        $codigo = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        CodigoOtp::create([
            'email'     => $request->email_usuario,
            'codigo'    => $codigo,
            'usado'     => false,
            'expira_en' => now()->addMinutes(15),
        ]);

        // Envia el codigo por email (configurar MAIL_* en .env)
        Mail::raw(
            "Tu codigo de recuperacion SOS Go es: {$codigo}\nExpira en 15 minutos.",
            fn($m) => $m->to($request->email_usuario)->subject('Recuperacion de contrasena - SOS Go')
        );

        return response()->json(['message' => 'Codigo enviado al correo registrado']);
    }

    // Verifica el OTP y cambia la contrasena
    public function resetear(Request $request): JsonResponse
    {
        $request->validate([
            'email_usuario'    => 'required|email|exists:usuarios,email_usuario',
            'codigo'           => 'required|string|size:6',
            'password_usuario' => 'required|string|min:8|confirmed',
        ]);

        $otp = CodigoOtp::where('email', $request->email_usuario)
            ->where('codigo', $request->codigo)
            ->where('usado', false)
            ->latest()
            ->first();

        if (!$otp || !$otp->estaVigente()) {
            return response()->json(['message' => 'Codigo invalido o expirado'], 422);
        }

        $usuario = Usuario::where('email_usuario', $request->email_usuario)->firstOrFail();
        $usuario->update(['password_usuario' => Hash::make($request->password_usuario)]);

        // Invalida el codigo y revoca todos los tokens activos
        $otp->update(['usado' => true]);
        $usuario->tokens()->delete();

        return response()->json(['message' => 'Contrasena actualizada correctamente']);
    }

    // Verifica si un codigo OTP es valido (sin cambiar la contrasena)
    public function verificar(Request $request): JsonResponse
    {
        $request->validate([
            'email_usuario' => 'required|email',
            'codigo'        => 'required|string|size:6',
        ]);

        $otp = CodigoOtp::where('email', $request->email_usuario)
            ->where('codigo', $request->codigo)
            ->where('usado', false)
            ->latest()
            ->first();

        $valido = $otp && $otp->estaVigente();

        return response()->json(['valido' => $valido]);
    }
}
