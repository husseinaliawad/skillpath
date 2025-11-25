<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TestAttempt extends Model
{
    use HasFactory;

    protected $fillable = [
        'contractor_profile_id',
        'test_id',
        'score',
        'status',
        'answers',
        'assigned_by',
        'started_at',
        'finished_at',
        'metadata',
    ];

    protected $casts = [
        'answers' => 'array',
        'started_at' => 'datetime',
        'finished_at' => 'datetime',
        'metadata' => 'array',
    ];

    public function contractorProfile()
    {
        return $this->belongsTo(ContractorProfile::class);
    }

    public function test()
    {
        return $this->belongsTo(Test::class);
    }

    public function assignedBy()
    {
        return $this->belongsTo(User::class, 'assigned_by');
    }
}
