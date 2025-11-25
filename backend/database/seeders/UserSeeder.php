<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    use WithoutModelEvents;

    public function run(): void
    {
        $this->createUser([
            'name' => 'Supervisor Admin',
            'username' => 'admin',
            'email' => 'admin@example.com',
            'password' => 'admin123',
            'role' => 'trainer',
        ]);

        $this->createUser([
            'name' => 'Exam Creator',
            'username' => 'examcreator',
            'email' => 'examcreator@example.com',
            'password' => 'examcreator123',
            'role' => 'exam_creator',
        ]);
    }

    private function createUser(array $attributes): void
    {
        User::updateOrCreate(
            ['username' => $attributes['username']],
            [
                'name' => $attributes['name'],
                'email' => $attributes['email'],
                'role' => $attributes['role'],
                'password' => Hash::make($attributes['password']),
            ]
        );
    }
}
