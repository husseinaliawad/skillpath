<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('contractor_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->string('id_number')->unique();
            $table->string('phone');
            $table->string('email')->unique();
            $table->enum('certification_type', ['solarPowerDesigner', 'solarPowerInstaller'])->default('solarPowerDesigner');
            $table->string('profile_photo_path')->nullable();
            $table->json('document_paths')->nullable();
            $table->enum('status', [
                'submitted',
                'rejected',
                'approved',
                'pendingPayment',
                'pendingTrainerVerification',
                'readyForTest',
                'testAssigned',
                'testCompleted',
                'passed',
                'failed',
                'failedEligibleForRebook',
            ])->default('submitted');
            $table->text('rejection_comment')->nullable();
            $table->string('sadad_number')->nullable();
            $table->string('booked_session_id')->nullable();
            $table->json('test_attempt_ids')->nullable();
            $table->string('failed_in_session_id')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('contractor_profiles');
    }
};
