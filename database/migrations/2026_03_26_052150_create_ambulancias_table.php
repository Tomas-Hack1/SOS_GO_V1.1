<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('ambulancias', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relaciones ──────────────────────────────────
            $table->foreignId('tipo_id')
                  ->constrained('tipos_ambulancia')
                  ->onDelete('restrict');

            $table->foreignId('estacion_id')
                  ->constrained('estaciones')
                  ->onDelete('restrict');

            // ── Datos del vehículo ──────────────────────────
            $table->string('placa_ambulancia', 10)->unique();
            $table->string('nombre_ambulancia', 100)->nullable();
            $table->enum('estado_ambulancia', [
                'disponible',
                'en_servicio',
                'mantenimiento'
            ])->default('disponible');
            $table->boolean('gps_activo_ambulancia')->default(false);

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('ambulancias');
    }
};