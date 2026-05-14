<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void {
        Schema::create('solicitudes', function (Blueprint $table) {

            // ── Clave primaria ──────────────────────────────
            $table->id();

            // ── Relaciones ──────────────────────────────────
            $table->foreignId('usuario_id')
                  ->constrained('usuarios')
                  ->onDelete('restrict');

            // Nullable: se asigna cuando el paramédico acepta
            $table->foreignId('ambulancia_id')
                  ->nullable()
                  ->constrained('ambulancias')
                  ->onDelete('restrict');

            $table->foreignId('tipo_emergencia_id')
                  ->constrained('tipos_emergencia')
                  ->onDelete('restrict');

            // ── Ubicación del paciente ──────────────────────
            $table->decimal('lat_solicitud', 10, 7);
            $table->decimal('lng_solicitud', 10, 7);

            // ── Detalles de la solicitud ────────────────────
            $table->text('notas_solicitud')->nullable();
            $table->boolean('es_para_otro_solicitud')->default(false);
            $table->tinyInteger('tiempo_estimado_solicitud')
                  ->unsigned()
                  ->nullable();

            // ── Registro temporal ───────────────────────────
            $table->dateTime('fecha_hora_solicitud')->useCurrent();

            // ── Timestamps automáticos ──────────────────────
            $table->timestamps();
        });
    }

    public function down(): void {
        Schema::dropIfExists('solicitudes');
    }
};