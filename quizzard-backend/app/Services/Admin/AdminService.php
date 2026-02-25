<?php

namespace App\Services\Admin;

use App\Repositories\UserRepository;
use App\Repositories\AnnouncementRepository;

class AdminService
{
    public function __construct(
        protected UserRepository $userRepository,
        protected AnnouncementRepository $announcementRepository,
    ) {}

    // ─── User Management ────────────────────────────────────────

    public function getAllUsers()
    {
        return $this->userRepository->getUsersByRole('teacher')
            ->merge($this->userRepository->getUsersByRole('student'))
            ->sortByDesc('created_at')
            ->values();
    }

    public function getPendingUsers()
    {
        return $this->userRepository->getPendingUsers();
    }

    public function approveUser(int $userId)
    {
        $user = $this->userRepository->findById($userId);

        if (!$user) {
            return ['success' => false, 'message' => 'User not found.', 'code' => 404];
        }

        if ($user->role === 'admin') {
            return ['success' => false, 'message' => 'Admin accounts cannot be modified.', 'code' => 403];
        }

        if ($user->status === 'approved') {
            return ['success' => false, 'message' => 'User is already approved.', 'code' => 422];
        }

        $user = $this->userRepository->approveUser($user);

        return [
            'success' => true,
            'message' => 'User approved successfully.',
            'user' => $this->formatUser($user),
        ];
    }

    public function deactivateUser(int $userId)
    {
        $user = $this->userRepository->findById($userId);

        if (!$user) {
            return ['success' => false, 'message' => 'User not found.', 'code' => 404];
        }

        if ($user->role === 'admin') {
            return ['success' => false, 'message' => 'Admin accounts cannot be modified.', 'code' => 403];
        }

        if ($user->status === 'deactivated') {
            return ['success' => false, 'message' => 'User is already deactivated.', 'code' => 422];
        }

        $user = $this->userRepository->deactivateUser($user);

        return [
            'success' => true,
            'message' => 'User deactivated successfully.',
            'user' => $this->formatUser($user),
        ];
    }

    // ─── Announcements ───────────────────────────────────────────

    public function getAllAnnouncements()
    {
        return $this->announcementRepository->getAll();
    }

    public function createAnnouncement(int $adminId, array $data)
    {
        $announcement = $this->announcementRepository->create([
            'admin_id' => $adminId,
            'title'    => $data['title'],
            'body'     => $data['body'],
        ]);

        return [
            'success'      => true,
            'message'      => 'Announcement created successfully.',
            'announcement' => $announcement,
        ];
    }

    public function updateAnnouncement(int $announcementId, array $data)
    {
        $announcement = $this->announcementRepository->findById($announcementId);

        if (!$announcement) {
            return ['success' => false, 'message' => 'Announcement not found.', 'code' => 404];
        }

        $announcement = $this->announcementRepository->update($announcement, $data);

        return [
            'success'      => true,
            'message'      => 'Announcement updated successfully.',
            'announcement' => $announcement,
        ];
    }

    public function deleteAnnouncement(int $announcementId)
    {
        $announcement = $this->announcementRepository->findById($announcementId);

        if (!$announcement) {
            return ['success' => false, 'message' => 'Announcement not found.', 'code' => 404];
        }

        $this->announcementRepository->delete($announcement);

        return ['success' => true, 'message' => 'Announcement deleted successfully.'];
    }

    // ─── Helpers ─────────────────────────────────────────────────

    private function formatUser($user): array
    {
        return [
            'id'     => $user->id,
            'name'   => $user->name,
            'email'  => $user->email,
            'role'   => $user->role,
            'status' => $user->status,
        ];
    }
}