<?php

namespace App\Services\Teacher;

use App\Repositories\UserRepository;
use App\Repositories\QuizRepository;
use App\Repositories\QuestionRepository;
use App\Repositories\ChoiceRepository;
use App\Repositories\MatchingPairRepository;
use Illuminate\Support\Facades\Log;

class TeacherService
{
    public function __construct(
        protected UserRepository $userRepository,
        protected QuizRepository $quizRepository,
        protected QuestionRepository $questionRepository,
        protected ChoiceRepository $choiceRepository,
        protected MatchingPairRepository $matchingPairRepository,
    ) {}

    // ─── Profile ───────────────────────────────────────────────

    public function getProfile(int $teacherId)
    {
        return $this->userRepository->findById($teacherId);
    }

    // ─── Quiz Management ───────────────────────────────────────

    public function getMyQuizzes(int $teacherId)
    {
        return $this->quizRepository->getByTeacher($teacherId);
    }

    public function getQuizDetail(int $teacherId, int $quizId)
    {
        $quiz = $this->quizRepository->findByIdWithQuestions($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if ($quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This quiz does not belong to you.', 'status' => 403];
        }

        return $quiz;
    }

    public function createQuiz(int $teacherId, array $data)
    {
        $data['teacher_id'] = $teacherId;
        return $this->quizRepository->create($data);
    }

    public function updateQuiz(int $teacherId, int $quizId, array $data)
    {
        $quiz = $this->quizRepository->findById($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if ($quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This quiz does not belong to you.', 'status' => 403];
        }

        return $this->quizRepository->update($quiz, $data);
    }

    public function deleteQuiz(int $teacherId, int $quizId)
    {
        $quiz = $this->quizRepository->findById($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if ($quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This quiz does not belong to you.', 'status' => 403];
        }

        $this->quizRepository->delete($quiz);
        return ['success' => true];
    }

    public function publishQuiz(int $teacherId, int $quizId)
    {
        $quiz = $this->quizRepository->findById($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if ($quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This quiz does not belong to you.', 'status' => 403];
        }

        $questions = $this->questionRepository->getByQuiz($quizId);

        if ($questions->isEmpty()) {
            return ['error' => 'Cannot publish a quiz with no questions.', 'status' => 422];
        }

        return $this->quizRepository->publish($quiz);
    }

    public function unpublishQuiz(int $teacherId, int $quizId)
    {
        $quiz = $this->quizRepository->findById($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if ($quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This quiz does not belong to you.', 'status' => 403];
        }

        return $this->quizRepository->unpublish($quiz);
    }

    // ─── Question Management ───────────────────────────────────

    public function addQuestion(int $teacherId, int $quizId, array $data)
    {
        $quiz = $this->quizRepository->findById($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if ($quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This quiz does not belong to you.', 'status' => 403];
        }

        $data['quiz_id'] = $quizId;
        return $this->questionRepository->create($data);
    }

    public function updateQuestion(int $teacherId, int $questionId, array $data)
    {
        $question = $this->questionRepository->findById($questionId);

        if (!$question) {
            return ['error' => 'Question not found.', 'status' => 404];
        }

        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This question does not belong to you.', 'status' => 403];
        }

        return $this->questionRepository->update($question, $data);
    }

    public function deleteQuestion(int $teacherId, int $questionId)
    {
        $question = $this->questionRepository->findById($questionId);

        if (!$question) {
            return ['error' => 'Question not found.', 'status' => 404];
        }

        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This question does not belong to you.', 'status' => 403];
        }

        $this->questionRepository->delete($question);
        return ['success' => true];
    }

    // ─── Choice Management ─────────────────────────────────────

    public function addChoice(int $teacherId, int $questionId, array $data)
    {
        $question = $this->questionRepository->findById($questionId);

        if (!$question) {
            return ['error' => 'Question not found.', 'status' => 404];
        }

        if (!in_array($question->question_type, ['multiple_choice', 'true_or_false'])) {
            return ['error' => 'Choices can only be added to multiple_choice or true_or_false questions.', 'status' => 422];
        }

        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This question does not belong to you.', 'status' => 403];
        }

        $data['question_id'] = $questionId;
        return $this->choiceRepository->create($data);
    }

    public function updateChoice(int $teacherId, int $choiceId, array $data)
    {
        $choice = $this->choiceRepository->findById($choiceId);

        if (!$choice) {
            return ['error' => 'Choice not found.', 'status' => 404];
        }

        $question = $this->questionRepository->findById($choice->question_id);
        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This choice does not belong to you.', 'status' => 403];
        }

        return $this->choiceRepository->update($choice, $data);
    }

    public function deleteChoice(int $teacherId, int $choiceId)
    {
        $choice = $this->choiceRepository->findById($choiceId);

        if (!$choice) {
            return ['error' => 'Choice not found.', 'status' => 404];
        }

        $question = $this->questionRepository->findById($choice->question_id);
        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This choice does not belong to you.', 'status' => 403];
        }

        $this->choiceRepository->delete($choice);
        return ['success' => true];
    }

    // ─── Matching Pair Management ──────────────────────────────

    public function addMatchingPair(int $teacherId, int $questionId, array $data)
    {
        $question = $this->questionRepository->findById($questionId);

        if (!$question) {
            return ['error' => 'Question not found.', 'status' => 404];
        }

        if ($question->question_type !== 'matching_type') {
            return ['error' => 'Matching pairs can only be added to matching_type questions.', 'status' => 422];
        }

        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This question does not belong to you.', 'status' => 403];
        }

        $data['question_id'] = $questionId;
        return $this->matchingPairRepository->create($data);
    }

    public function updateMatchingPair(int $teacherId, int $pairId, array $data)
    {
        $pair = $this->matchingPairRepository->findById($pairId);

        if (!$pair) {
            return ['error' => 'Matching pair not found.', 'status' => 404];
        }

        $question = $this->questionRepository->findById($pair->question_id);
        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This matching pair does not belong to you.', 'status' => 403];
        }

        return $this->matchingPairRepository->update($pair, $data);
    }

    public function deleteMatchingPair(int $teacherId, int $pairId)
    {
        $pair = $this->matchingPairRepository->findById($pairId);

        if (!$pair) {
            return ['error' => 'Matching pair not found.', 'status' => 404];
        }

        $question = $this->questionRepository->findById($pair->question_id);
        $quiz = $this->quizRepository->findById($question->quiz_id);

        if (!$quiz || $quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This matching pair does not belong to you.', 'status' => 403];
        }

        $this->matchingPairRepository->delete($pair);
        return ['success' => true];
    }

    // ─── Results ───────────────────────────────────────────────

    public function getQuizResults(int $teacherId, int $quizId)
    {
        $quiz = $this->quizRepository->findById($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if ($quiz->teacher_id !== $teacherId) {
            return ['error' => 'Forbidden. This quiz does not belong to you.', 'status' => 403];
        }

        return $quiz->attempts()->with('student')->get()->map(function ($attempt) {
            return [
                'student_name' => $attempt->student->name,
                'score'        => $attempt->score,
                'total'        => $attempt->total_questions,
                'percentage'   => $attempt->percentage,
                'is_passed'    => $attempt->is_passed,
                'completed_at' => $attempt->completed_at,
            ];
        });
    }
}