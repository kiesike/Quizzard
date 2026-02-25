<?php

namespace App\Repositories;

use App\Models\Quiz;
use Illuminate\Database\Eloquent\Collection;

class QuizRepository
{
    public function create(array $data): Quiz
    {
        return Quiz::create($data);
    }

    public function findById(int $id): ?Quiz
    {
        return Quiz::find($id);
    }

    public function findByIdWithQuestions(int $id): ?Quiz
    {
        return Quiz::with([
            'questions.choices',
            'questions.matchingPairs',
        ])->find($id);
    }

    public function getByTeacher(int $teacherId): Collection
    {
        return Quiz::where('teacher_id', $teacherId)->get();
    }

    public function update(Quiz $quiz, array $data): Quiz
    {
        $quiz->update($data);
        return $quiz;
    }

    public function delete(Quiz $quiz): void
    {
        $quiz->delete();
    }

    public function publish(Quiz $quiz): Quiz
    {
        $quiz->update(['is_published' => true]);
        return $quiz;
    }

    public function unpublish(Quiz $quiz): Quiz
    {
        $quiz->update(['is_published' => false]);
        return $quiz;
    }

    public function getPublishedQuizzes(): Collection
    {
        return Quiz::where('is_published', true)->get();
    }
}