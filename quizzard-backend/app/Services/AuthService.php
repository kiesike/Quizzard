<?php

namespace App\Services;

use App\Repositories\UserRepository;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService
{
    public function __construct(
        protected UserRepository $userRepository
    ) {}

    public function register(array $data): array
    {
        $user = $this->userRepository->create([
            'name' => $data['name'],
            'email' => $data['email'],
            'password' => $data['password'],
            'role' => $data['role'],
            'status' => 'pending',
        ]);

        return [
            'message' => 'Registration successful! Your account is pending admin approval. You will be able to log in once your account has been approved.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
                'status' => $user->status,
            ],
        ];
    }

    public function login(array $data): array
    {
        $user = $this->userRepository->findByEmail($data['email']);

        if (!$user) {
            throw ValidationException::withMessages([
                'email' => ['No account found with this email address.'],
            ]);
        }

        if ($user->is_locked) {
            throw ValidationException::withMessages([
                'email' => ['Your account has been locked due to too many failed login attempts. Please contact the administrator.'],
            ]);
        }

        if ($user->status === 'pending') {
            throw ValidationException::withMessages([
                'email' => ['Your account is pending admin approval. Please wait for your account to be approved.'],
            ]);
        }

        if ($user->status === 'deactivated') {
            throw ValidationException::withMessages([
                'email' => ['Your account has been deactivated. Please contact the administrator.'],
            ]);
        }

        if (!Hash::check($data['password'], $user->password)) {
            $this->userRepository->incrementFailedAttempts($user);
            $user->refresh();

            if ($user->failed_login_attempts >= 5) {
                $this->userRepository->lockAccount($user);
                throw ValidationException::withMessages([
                    'email' => ['Your account has been locked due to too many failed login attempts. Please contact the administrator.'],
                ]);
            }

            $remaining = 5 - $user->failed_login_attempts;
            throw ValidationException::withMessages([
                'password' => ["Incorrect password. You have {$remaining} attempt(s) remaining before your account is locked."],
            ]);
        }

        $this->userRepository->resetFailedAttempts($user);
        $token = $user->createToken('auth_token')->plainTextToken;

        return [
            'message' => 'Login successful.',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
                'status' => $user->status,
            ],
        ];
    }

    public function logout($user): array
    {
        $user->currentAccessToken()->delete();

        return [
            'message' => 'Logged out successfully.',
        ];
    }
}