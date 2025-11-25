<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ContractorController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\QuestionController;
use App\Http\Controllers\Api\TestController;
use Illuminate\Support\Facades\Route;

Route::post('auth/login', [AuthController::class, 'login']);
Route::post('auth/register', [AuthController::class, 'register']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('auth/logout', [AuthController::class, 'logout']);
    Route::get('contractors', [ContractorController::class, 'index']);
    Route::get('contractors/me', [ContractorController::class, 'me']);
    Route::post('contractors', [ContractorController::class, 'store']);
    Route::put('contractors/{contractor}', [ContractorController::class, 'update']);
    Route::get('tests', [TestController::class, 'index']);
    Route::post('tests', [TestController::class, 'store']);
    Route::get('tests/{test}', [TestController::class, 'show']);
    Route::post('tests/{test}/assign', [TestController::class, 'assign']);
    Route::get('questions', [QuestionController::class, 'index']);
    Route::get('notifications', [NotificationController::class, 'index']);
    Route::post('notifications', [NotificationController::class, 'store']);
    Route::post('notifications/{notification}/read', [NotificationController::class, 'markAsRead']);
});
