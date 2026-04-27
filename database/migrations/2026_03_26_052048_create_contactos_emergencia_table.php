 <?php

 use Illuminate\Database\Migrations\Migration;
 use Illuminate\Database\Schema\Blueprint;
 use Illuminate\Support\Facades\Schema;

 return new class extends Migration {

     public function up(): void {
         Schema::create('contactos_emergencia', function (Blueprint $table) {

             // ── Clave primaria ──────────────────────────────
             $table->id();

             // ── Relación con usuarios ───────────────────────
             $table->foreignId('usuario_id')
                    ->constrained('usuarios')
                    ->onDelete('cascade');

             // ── Datos del contacto ──────────────────────────
             $table->string('nombre_contacto', 150);
             $table->string('telefono_contacto', 15);
             $table->string('relacion_contacto', 50)->nullable();

             // ── Timestamps automáticos ──────────────────────
             $table->timestamps();
         });
     }

     public function down(): void {
         Schema::dropIfExists('contactos_emergencia');
     }
 };