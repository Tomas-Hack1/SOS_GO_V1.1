<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('seguimiento', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relación con solicitudes ────────────────────
            $table->foreignId('solicitud_id')
                  ->constrained('solicitudes')
                  ->onDelete('cascade');

            // ── Estado del paciente ─────────────────────────
            $table->enum('estado_paciente_seguimiento', [
                'estable',
                'critico',
                'fallecido'
            ]);

            // ── Reporte del paramédico ──────────────────────
            $table->text('notas_seguimiento')->nullable();

            // ── Cuándo se registró ──────────────────────────
            $table->dateTime('timestamp_seguimiento')->useCurrent();

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('seguimiento');
    }
};