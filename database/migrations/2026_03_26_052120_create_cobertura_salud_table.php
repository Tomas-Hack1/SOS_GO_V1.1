<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('cobertura_salud', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relación con usuarios ───────────────────────
            $table->foreignId('usuario_id')
                  ->constrained('usuarios')
                  ->onDelete('restrict');

            // ── Datos de cobertura ──────────────────────────
            $table->string('eps_cobertura', 100)->nullable();
            $table->string('arl_cobertura', 100)->nullable();
            $table->enum('regimen_cobertura', [
                'contributivo',
                'subsidiado',
                'especial'
            ])->nullable();

            // ── Booleanos de cobertura ──────────────────────
            $table->boolean('soat_vigente_cobertura')->default(false);
            $table->boolean('donante_organos_cobertura')->default(false);

            // ── Vigencia ────────────────────────────────────
            $table->date('fecha_inicio_cobertura')->nullable();
            $table->date('fecha_fin_cobertura')->nullable();
            // fecha_fin nullable = cobertura aún vigente

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('cobertura_salud');
    }
};