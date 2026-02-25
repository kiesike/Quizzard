<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        User::create([
            'name' => 'Super Admin',
            'email' => 'admin@quizzard.com',
            'password' => 'Admin@1234',
            'role' => 'admin',
            'status' => 'approved',
        ]);
    }
}