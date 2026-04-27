<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('codigos_otp', function (Blueprint $table) {
            $table->id();
            $table->string('email', 100)->index();
            $table->string('codigo', 6);
            $table->boolean('usado')->default(false);
            $table->timestamp('expira_en');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('codigos_otp');
    }
};
