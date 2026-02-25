<?php

namespace App\Repositories;

use App\Models\Question;
use Illuminate\Database\Eloquent\Collection;

class QuestionRepository
{
    public function create(array $data): Question
    {
        return Question::create($data);
    }

    public function findById(int $id): ?Question
    {
        return Question::find($id);
    }

    public function findByIdWithChoices(int $id): ?Question
    {
        return Question::with('choices')->find($id);
    }

    public function update(Question $question, array $data): Question
    {
        $question->update($data);
        return $question;
    }

    public function delete(Question $question): void
    {
        $question->delete();
    }

    public function getByQuiz(int $quizId): Collection
    {
        return Question::where('quiz_id', $quizId)->get();
    }
}