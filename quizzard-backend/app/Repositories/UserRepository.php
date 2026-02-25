<?php

namespace App\Repositories;

use App\Models\User;
use Illuminate\Database\Eloquent\Collection;

class UserRepository
{
    public function create(array $data): User
    {
        return User::create($data);
    }

    public function findByEmail(string $email): ?User
    {
        return User::where('email', $email)->first();
    }

    public function findById(int $id): ?User
    {
        return User::find($id);
    }

    public function update(User $user, array $data): User
    {
        $user->update($data);
        return $user->fresh();
    }

    public function getAllUsers(): Collection
    {
        return User::all();
    }

    public function getUsersByRole(string $role): Collection
    {
        return User::where('role', $role)->orderBy('created_at', 'desc')->get();
    }

    public function getUsersByStatus(string $status): Collection
    {
        return User::where('status', $status)->orderBy('created_at', 'desc')->get();
    }

    public function getPendingUsers(): Collection
    {
        return User::where('status', 'pending')
            ->where('role', '!=', 'admin')
            ->orderBy('created_at', 'desc')
            ->get();
    }

    public function incrementFailedAttempts(User $user): void
    {
        $user->increment('failed_login_attempts');
    }

    public function resetFailedAttempts(User $user): void
    {
        $this->update($user, [
            'failed_login_attempts' => 0,
            'is_locked' => false,
            'locked_at' => null,
        ]);
    }

    public function lockAccount(User $user): void
    {
        $this->update($user, [
            'is_locked' => true,
            'locked_at' => now(),
        ]);
    }

    public function approveUser(User $user): User
    {
        return $this->update($user, ['status' => 'approved']);
    }

    public function deactivateUser(User $user): User
    {
        return $this->update($user, ['status' => 'deactivated']);
    }
}