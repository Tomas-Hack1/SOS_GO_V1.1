<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('historial_estados', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relación con solicitudes ────────────────────
            $table->foreignId('solicitud_id')
                  ->constrained('solicitudes')
                  ->onDelete('cascade');

            // ── Estado registrado ───────────────────────────
            $table->enum('estado_historial', [
                'pendiente',
                'asignada',
                'en_camino',
                'en_escena',
                'finalizada',
                'cancelada'
            ]);

            // ── Cuándo ocurrió ──────────────────────────────
            $table->dateTime('timestamp_historial')->useCurrent();

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('historial_estados');
    }
};