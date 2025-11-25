<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ContractorProfile;
use App\Models\Test;
use App\Models\TestAttempt;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class TestController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $tests = Test::with('questions')->paginate(15);

        return response()->json($tests);
    }

    public function store(Request $request): JsonResponse
    {
        $attributes = $request->validate([
            'title' => 'required|string',
            'description' => 'nullable|string',
            'duration_minutes' => 'nullable|integer|min:1',
            'status' => 'nullable|in:draft,published,archived',
            'scheduled_at' => 'nullable|date',
            'metadata' => 'nullable|array',
        ]);

        $test = Test::create(array_merge($attributes, [
            'assigned_by' => $request->user()->id,
        ]));

        return response()->json(['data' => $test]);
    }

    public function assign(Request $request, Test $test): JsonResponse
    {
        $attributes = $request->validate([
            'contractor_profile_id' => 'required|exists:contractor_profiles,id',
        ]);

        $contractor = ContractorProfile::findOrFail($attributes['contractor_profile_id']);

        $attempt = TestAttempt::create([
            'contractor_profile_id' => $contractor->id,
            'test_id' => $test->id,
            'status' => 'assigned',
            'assigned_by' => $request->user()->id,
        ]);

        return response()->json(['data' => $attempt]);
    }

    public function show(Test $test): JsonResponse
    {
        $test->load('questions');

        return response()->json(['data' => $test]);
    }
}
