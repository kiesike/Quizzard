<?php

namespace App\Repositories;

use App\Models\MatchingPair;
use Illuminate\Database\Eloquent\Collection;

class MatchingPairRepository
{
    public function create(array $data): MatchingPair
    {
        return MatchingPair::create($data);
    }

    public function findById(int $id): ?MatchingPair
    {
        return MatchingPair::find($id);
    }

    public function update(MatchingPair $pair, array $data): MatchingPair
    {
        $pair->update($data);
        return $pair;
    }

    public function delete(MatchingPair $pair): void
    {
        $pair->delete();
    }

    public function getByQuestion(int $questionId): Collection
    {
        return MatchingPair::where('question_id', $questionId)->get();
    }
}