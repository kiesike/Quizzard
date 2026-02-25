<?php

namespace App\Repositories;

use App\Models\QuizAttempt;
use App\Models\AttemptAnswer;
use Illuminate\Database\Eloquent\Collection;

class AttemptRepository
{
    public function create(array $data): QuizAttempt
    {
        return QuizAttempt::create($data);
    }

    public function findById(int $id): ?QuizAttempt
    {
        return QuizAttempt::find($id);
    }

    public function findByIdWithAnswers(int $id): ?QuizAttempt
    {
        return QuizAttempt::with([
            'answers.question.choices',
            'answers.question.matchingPairs',
        ])->find($id);
    }

    public function getByStudent(int $studentId): Collection
    {
        return QuizAttempt::with('quiz')
            ->where('student_id', $studentId)
            ->get();
    }

    public function update(QuizAttempt $attempt, array $data): QuizAttempt
    {
        $attempt->update($data);
        return $attempt;
    }

    public function saveAnswer(array $data): AttemptAnswer
    {
        return AttemptAnswer::create($data);
    }
}