<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('turnos', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relaciones ──────────────────────────────────
            $table->foreignId('paramedico_id')
                  ->constrained('paramedicos')
                  ->onDelete('restrict');

            $table->foreignId('ambulancia_id')
                  ->constrained('ambulancias')
                  ->onDelete('restrict');

            // ── Control del turno ───────────────────────────
            $table->dateTime('hora_inicio_turno')->useCurrent();
            $table->dateTime('hora_fin_turno')->nullable();
            $table->enum('estado_turno', [
                'activo',
                'finalizado'
            ])->default('activo');

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('turnos');
    }
};