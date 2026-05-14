<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('ubicaciones_ambulancia', function (Blueprint $table) {
            $table->id();
            $table->foreignId('ambulancia_id')->constrained('ambulancias')->cascadeOnDelete();
            $table->decimal('lat', 10, 7);
            $table->decimal('lng', 10, 7);
            $table->unsignedSmallInteger('velocidad_kmh')->default(0);
            $table->timestamp('registrado_en')->useCurrent();
            // Sin timestamps() — usamos registrado_en como unico timestamp
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('ubicaciones_ambulancia');
    }
};
