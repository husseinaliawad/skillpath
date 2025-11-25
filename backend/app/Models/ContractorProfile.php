<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ContractorProfile extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'name',
        'id_number',
        'phone',
        'email',
        'certification_type',
        'profile_photo_path',
        'document_paths',
        'status',
        'rejection_comment',
        'sadad_number',
        'booked_session_id',
        'test_attempt_ids',
        'failed_in_session_id',
    ];

    protected $casts = [
        'document_paths' => 'array',
        'test_attempt_ids' => 'array',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function attempts()
    {
        return $this->hasMany(TestAttempt::class);
    }

    public function notifications()
    {
        return $this->hasMany(Notification::class);
    }
}
