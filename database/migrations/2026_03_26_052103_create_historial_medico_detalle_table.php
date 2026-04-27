<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('historial_medico_detalle', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relación con usuarios ───────────────────────
            $table->foreignId('usuario_id')
                  ->constrained('usuarios')
                  ->onDelete('restrict');

            // ── Clasificación del registro médico ───────────
            $table->enum('tipo_historial', [
                'alergia',
                'condicion',
                'medicamento',
                'cirugia'
            ]);

            // ── Contenido ───────────────────────────────────
            $table->string('descripcion_historial', 255);
            $table->date('fecha_inicio_historial')->nullable();
            $table->boolean('activo_historial')->default(true);

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('historial_medico_detalle');
    }
};