<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ContractorProfile;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ContractorController extends Controller
{
    public function me(Request $request): JsonResponse
    {
        $profile = $request->user()?->contractorProfile;

        if (! $profile) {
            return response()->json(['data' => null]);
        }

        return response()->json(['data' => $profile]);
    }

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->role === 'contractor') {
            $profile = $user->contractorProfile;
            return response()->json(['data' => $profile ? [$profile] : []]);
        }

        $contractors = ContractorProfile::with('user')->get();
        return response()->json(['data' => $contractors]);
    }

    public function store(Request $request): JsonResponse
    {
        $attributes = $request->validate([
            'name' => 'required|string',
            'id_number' => 'required|string|unique:contractor_profiles,id_number',
            'phone' => 'required|string',
            'email' => 'required|email',
            'certification_type' => 'required|in:solarPowerDesigner,solarPowerInstaller',
        ]);

        $profile = $request->user()->contractorProfile()
            ->updateOrCreate([], $attributes);

        return response()->json(['data' => $profile]);
    }

    public function update(Request $request, ContractorProfile $contractor): JsonResponse
    {
        $this->authorizeResource($contractor);

        $attributes = $request->validate([
            'phone' => 'sometimes|string',
            'name' => 'sometimes|string',
            'status' => 'sometimes|string',
            'rejection_comment' => 'nullable|string',
            'sadad_number' => 'nullable|string',
            'booked_session_id' => 'nullable|string',
        ]);

        $contractor->update($attributes);

        return response()->json(['data' => $contractor]);
    }

    private function authorizeResource(ContractorProfile $contractor): void
    {
        if (optional(request()->user())->id !== $contractor->user_id) {
            abort(403);
        }
    }
}
