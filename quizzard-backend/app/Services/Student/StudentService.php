<?php

namespace App\Services\Student;

use App\Repositories\UserRepository;
use App\Repositories\QuizRepository;
use App\Repositories\QuestionRepository;
use App\Repositories\AttemptRepository;
use App\Repositories\AnnouncementRepository;
use Carbon\Carbon;

class StudentService
{
    public function __construct(
        protected UserRepository $userRepository,
        protected QuizRepository $quizRepository,
        protected QuestionRepository $questionRepository,
        protected AttemptRepository $attemptRepository,
        protected AnnouncementRepository $announcementRepository,
    ) {}

    // ─── Profile ───────────────────────────────────────────────

    public function getProfile(int $studentId)
    {
        return $this->userRepository->findById($studentId);
    }

    // ─── Quizzes ───────────────────────────────────────────────

    public function getAvailableQuizzes(int $studentId)
    {
        return $this->quizRepository->getPublishedQuizzes()->map(function ($quiz) use ($studentId) {
            $attempts = \App\Models\QuizAttempt::where('student_id', $studentId)
                ->where('quiz_id', $quiz->id)
                ->whereNotNull('completed_at')
                ->orderBy('percentage', 'desc')
                ->get();

            $highestScore   = $attempts->isNotEmpty() ? $attempts->first()->percentage : null;
            $attemptCount   = $attempts->count();
            $hasPerfectScore = $attempts->where('percentage', 100)->isNotEmpty();

            return [
                'id'               => $quiz->id,
                'title'            => $quiz->title,
                'description'      => $quiz->description,
                'passing_score'    => $quiz->passing_score,
                'teacher_name'     => $quiz->teacher->name,
                'question_count'   => $quiz->questions->count(),
                'attempt_count'    => $attemptCount,
                'highest_score'    => $highestScore,
                'has_perfect_score' => $hasPerfectScore,
            ];
        });
    }

    public function getQuizDetail(int $quizId)
    {
        $quiz = $this->quizRepository->findByIdWithQuestions($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if (!$quiz->is_published) {
            return ['error' => 'This quiz is not available.', 'status' => 403];
        }

        // Strip correct answers before returning to student
        $questions = $quiz->questions->map(function ($question) {
            $questionData = [
                'id'            => $question->id,
                'question_text' => $question->question_text,
                'question_type' => $question->question_type,
                'order'         => $question->order,
            ];

            if ($question->question_type === 'multiple_choice' || $question->question_type === 'true_or_false') {
                // Return choices but strip is_correct
                $questionData['choices'] = $question->choices->map(function ($choice) {
                    return [
                        'id'          => $choice->id,
                        'choice_text' => $choice->choice_text,
                        'order'       => $choice->order,
                    ];
                });
            }

            if ($question->question_type === 'matching_type') {
                // Return left and right sides as separate shuffled arrays
                $questionData['left_sides']  = $question->matchingPairs->pluck('left_side')->shuffle()->values();
                $questionData['right_sides'] = $question->matchingPairs->pluck('right_side')->shuffle()->values();
            }

            // identification: no correct_answer exposed

            return $questionData;
        });

        return [
            'id'            => $quiz->id,
            'title'         => $quiz->title,
            'description'   => $quiz->description,
            'passing_score' => $quiz->passing_score,
            'questions'     => $questions,
        ];
    }

    // ─── Attempts ──────────────────────────────────────────────

    public function startQuiz(int $studentId, int $quizId)
    {
        $quiz = $this->quizRepository->findById($quizId);

        if (!$quiz) {
            return ['error' => 'Quiz not found.', 'status' => 404];
        }

        if (!$quiz->is_published) {
            return ['error' => 'This quiz is not available.', 'status' => 403];
        }

        // Check if student already has a perfect score
        $perfectAttempt = \App\Models\QuizAttempt::where('student_id', $studentId)
            ->where('quiz_id', $quizId)
            ->where('percentage', 100)
            ->whereNotNull('completed_at')
            ->first();

        if ($perfectAttempt) {
            return ['error' => 'You already have a perfect score on this quiz. You cannot retake it.', 'status' => 422];
        }

        // Check if student already has an incomplete attempt
        $existing = \App\Models\QuizAttempt::where('student_id', $studentId)
            ->where('quiz_id', $quizId)
            ->whereNull('completed_at')
            ->first();

        if ($existing) {
            return ['error' => 'You already have an incomplete attempt for this quiz.', 'status' => 422];
        }

        $attempt = $this->attemptRepository->create([
            'student_id' => $studentId,
            'quiz_id'    => $quizId,
            'started_at' => Carbon::now(),
        ]);

        return $attempt;
    }

    public function submitQuiz(int $studentId, int $attemptId, array $answers)
    {
        $attempt = $this->attemptRepository->findById($attemptId);

        if (!$attempt) {
            return ['error' => 'Attempt not found.', 'status' => 404];
        }

        if ($attempt->student_id !== $studentId) {
            return ['error' => 'Forbidden. This attempt does not belong to you.', 'status' => 403];
        }

        if ($attempt->completed_at !== null) {
            return ['error' => 'This attempt has already been submitted.', 'status' => 422];
        }

        $quiz      = $this->quizRepository->findByIdWithQuestions($attempt->quiz_id);
        $questions = $quiz->questions->keyBy('id');

        $score          = 0;
        $totalQuestions = $questions->count();

        foreach ($answers as $answer) {
            $questionId     = $answer['question_id'];
            $studentAnswer  = $answer['answer'] ?? null;

            if (!isset($questions[$questionId])) {
                continue;
            }

            $question  = $questions[$questionId];
            $isCorrect = false;

            if ($question->question_type === 'multiple_choice' || $question->question_type === 'true_or_false') {
                // Student submits a choice_id — check if that choice is correct
                $choice = $question->choices->firstWhere('id', $studentAnswer);
                if ($choice && $choice->is_correct) {
                    $isCorrect = true;
                }
            } elseif ($question->question_type === 'identification') {
                // Compare text case-insensitively and trimmed
                if (strtolower(trim($studentAnswer)) === strtolower(trim($question->correct_answer))) {
                    $isCorrect = true;
                }
            } elseif ($question->question_type === 'matching_type') {
                // Student submits JSON array of {left_side, right_side} pairs
                $submittedPairs = is_array($studentAnswer) ? $studentAnswer : json_decode($studentAnswer, true);
                $correctPairs   = $question->matchingPairs->map(function ($pair) {
                    return [
                        'left_side'  => strtolower(trim($pair->left_side)),
                        'right_side' => strtolower(trim($pair->right_side)),
                    ];
                })->toArray();

                $allCorrect = true;
                foreach ($submittedPairs as $submittedPair) {
                    $match = array_filter($correctPairs, function ($correct) use ($submittedPair) {
                        return strtolower(trim($submittedPair['left_side']))  === $correct['left_side']
                            && strtolower(trim($submittedPair['right_side'])) === $correct['right_side'];
                    });
                    if (empty($match)) {
                        $allCorrect = false;
                        break;
                    }
                }
                $isCorrect = $allCorrect;
            }

            if ($isCorrect) {
                $score++;
            }

            // Save the answer
            $this->attemptRepository->saveAnswer([
                'quiz_attempt_id' => $attemptId,
                'question_id'     => $questionId,
                'student_answer'  => is_array($studentAnswer) ? json_encode($studentAnswer) : $studentAnswer,
                'is_correct'      => $isCorrect,
            ]);
        }

        $percentage = $totalQuestions > 0 ? round(($score / $totalQuestions) * 100, 2) : 0;
        $isPassed   = $percentage >= $quiz->passing_score;

        $this->attemptRepository->update($attempt, [
            'score'           => $score,
            'total_questions' => $totalQuestions,
            'percentage'      => $percentage,
            'is_passed'       => $isPassed,
            'completed_at'    => Carbon::now(),
        ]);

        return [
            'attempt_id'      => $attemptId,
            'score'           => $score,
            'total_questions' => $totalQuestions,
            'percentage'      => $percentage,
            'is_passed'       => $isPassed,
            'passing_score'   => $quiz->passing_score,
        ];
    }

    public function getMyAttempts(int $studentId)
    {
        return $this->attemptRepository->getByStudent($studentId)->map(function ($attempt) use ($studentId) {
            // Calculate attempt number for this quiz
            $attemptNumber = \App\Models\QuizAttempt::where('student_id', $studentId)
                ->where('quiz_id', $attempt->quiz_id)
                ->where('id', '<=', $attempt->id)
                ->count();

            return [
                'attempt_id'     => $attempt->id,
                'quiz_title'     => $attempt->quiz->title,
                'attempt_number' => $attemptNumber,
                'score'          => $attempt->score,
                'total'          => $attempt->total_questions,
                'percentage'     => $attempt->percentage,
                'is_passed'      => $attempt->is_passed,
                'completed_at'   => $attempt->completed_at,
            ];
        });
    }

    public function getAttemptDetail(int $studentId, int $attemptId)
    {
        $attempt = $this->attemptRepository->findByIdWithAnswers($attemptId);

        if (!$attempt) {
            return ['error' => 'Attempt not found.', 'status' => 404];
        }

        if ($attempt->student_id !== $studentId) {
            return ['error' => 'Forbidden. This attempt does not belong to you.', 'status' => 403];
        }

        $answers = $attempt->answers->map(function ($answer) {
            $question = $answer->question;

            return [
                'question_text'   => $question->question_text,
                'question_type'   => $question->question_type,
                'student_answer'  => $answer->student_answer,
                'correct_answer'  => $this->resolveCorrectAnswer($question),
                'is_correct'      => $answer->is_correct,
            ];
        });

        return [
            'attempt_id'      => $attempt->id,
            'score'           => $attempt->score,
            'total_questions' => $attempt->total_questions,
            'percentage'      => $attempt->percentage,
            'is_passed'       => $attempt->is_passed,
            'completed_at'    => $attempt->completed_at,
            'answers'         => $answers,
        ];
    }

    // Resolves what the correct answer is for display in attempt detail
    private function resolveCorrectAnswer($question)
    {
        if ($question->question_type === 'identification') {
            return $question->correct_answer;
        }

        if ($question->question_type === 'multiple_choice' || $question->question_type === 'true_or_false') {
            $correct = $question->choices->firstWhere('is_correct', true);
            return $correct ? $correct->choice_text : null;
        }

        if ($question->question_type === 'matching_type') {
            return $question->matchingPairs->map(function ($pair) {
                return $pair->left_side . ' → ' . $pair->right_side;
            })->toArray();
        }

        return null;
    }

    // ─── Announcements ─────────────────────────────────────────

    public function getAnnouncements()
    {
        return $this->announcementRepository->getAll();
    }
}