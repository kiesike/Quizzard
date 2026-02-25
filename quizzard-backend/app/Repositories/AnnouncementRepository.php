<?php

namespace App\Repositories;

use App\Models\Announcement;
use Illuminate\Database\Eloquent\Collection;

class AnnouncementRepository
{
    public function getAll(): Collection
    {
        return Announcement::with('admin:id,name')
            ->orderBy('created_at', 'desc')
            ->get();
    }

    public function findById(int $id): ?Announcement
    {
        return Announcement::with('admin:id,name')->find($id);
    }

    public function create(array $data): Announcement
    {
        return Announcement::create($data);
    }

    public function update(Announcement $announcement, array $data): Announcement
    {
        $announcement->update($data);
        return $announcement->fresh('admin:id,name');
    }

    public function delete(Announcement $announcement): void
    {
        $announcement->delete();
    }
}