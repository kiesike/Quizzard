<?php

namespace App\Http\Controllers\API\Admin;

use App\Http\Controllers\Controller;
use App\Services\Admin\AdminService;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    public function __construct(protected AdminService $adminService) {}

    // ─── Users ───────────────────────────────────────────────────

    public function getAllUsers()
    {
        $users = $this->adminService->getAllUsers();
        return response()->json(['users' => $users], 200);
    }

    public function getPendingUsers()
    {
        $users = $this->adminService->getPendingUsers();
        return response()->json(['users' => $users], 200);
    }

    public function approveUser(int $userId)
    {
        $result = $this->adminService->approveUser($userId);

        if (!$result['success']) {
            return response()->json(['message' => $result['message']], $result['code']);
        }

        return response()->json([
            'message' => $result['message'],
            'user'    => $result['user'],
        ], 200);
    }

    public function deactivateUser(int $userId)
    {
        $result = $this->adminService->deactivateUser($userId);

        if (!$result['success']) {
            return response()->json(['message' => $result['message']], $result['code']);
        }

        return response()->json([
            'message' => $result['message'],
            'user'    => $result['user'],
        ], 200);
    }

    // ─── Announcements ───────────────────────────────────────────

    public function getAllAnnouncements()
    {
        $announcements = $this->adminService->getAllAnnouncements();
        return response()->json(['announcements' => $announcements], 200);
    }

    public function createAnnouncement(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'body'  => 'required|string',
        ]);

        $result = $this->adminService->createAnnouncement($request->user()->id, $validated);

        return response()->json([
            'message'      => $result['message'],
            'announcement' => $result['announcement'],
        ], 201);
    }

    public function updateAnnouncement(Request $request, int $announcementId)
    {
        $validated = $request->validate([
            'title' => 'sometimes|string|max:255',
            'body'  => 'sometimes|string',
        ]);

        $result = $this->adminService->updateAnnouncement($announcementId, $validated);

        if (!$result['success']) {
            return response()->json(['message' => $result['message']], $result['code']);
        }

        return response()->json([
            'message'      => $result['message'],
            'announcement' => $result['announcement'],
        ], 200);
    }

    public function deleteAnnouncement(int $announcementId)
    {
        $result = $this->adminService->deleteAnnouncement($announcementId);

        if (!$result['success']) {
            return response()->json(['message' => $result['message']], $result['code']);
        }

        return response()->json(['message' => $result['message']], 200);
    }
}