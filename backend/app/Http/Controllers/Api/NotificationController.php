<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->role === 'contractor') {
            $profile = $user->contractorProfile;
            if (! $profile) {
                return response()->json(['data' => []]);
            }

            $notifications = Notification::where('contractor_profile_id', $profile->id)
                ->orderByDesc('created_at')
                ->get();

            return response()->json(['data' => $notifications]);
        }

        $contractorId = $request->query('contractor_profile_id');
        $query = Notification::query();

        if ($contractorId) {
            $query->where('contractor_profile_id', $contractorId);
        }

        $notifications = $query->orderByDesc('created_at')->get();

        return response()->json(['data' => $notifications]);
    }

    public function store(Request $request): JsonResponse
    {
        $attributes = $request->validate([
            'contractor_profile_id' => 'required|exists:contractor_profiles,id',
            'title' => 'required|string',
            'body' => 'required|string',
            'data' => 'nullable|array',
        ]);

        $notification = Notification::create([
            'contractor_profile_id' => $attributes['contractor_profile_id'],
            'title' => $attributes['title'],
            'body' => $attributes['body'],
            'data' => $attributes['data'] ?? [],
        ]);

        return response()->json(['data' => $notification]);
    }

    public function markAsRead(Request $request, Notification $notification): JsonResponse
    {
        $notification->update([
            'read_at' => now(),
        ]);

        return response()->json(['data' => $notification]);
    }
}
