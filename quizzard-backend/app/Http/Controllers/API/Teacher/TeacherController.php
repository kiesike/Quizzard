<?php

namespace App\Http\Controllers\API\Teacher;

use App\Http\Controllers\Controller;
use App\Services\Teacher\TeacherService;
use Illuminate\Http\Request;

class TeacherController extends Controller
{
    public function __construct(protected TeacherService $teacherService) {}

    // ─── Profile ───────────────────────────────────────────────

    public function getProfile(Request $request)
    {
        $teacher = $this->teacherService->getProfile($request->user()->id);
        return response()->json($teacher);
    }

    // ─── Quiz Management ───────────────────────────────────────

    public function getMyQuizzes(Request $request)
    {
        $quizzes = $this->teacherService->getMyQuizzes($request->user()->id);
        return response()->json($quizzes);
    }

    public function getQuizDetail(Request $request, int $quizId)
    {
        $result = $this->teacherService->getQuizDetail($request->user()->id, $quizId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    public function createQuiz(Request $request)
    {
        $validated = $request->validate([
            'title'         => 'required|string|max:255',
            'description'   => 'nullable|string',
            'passing_score' => 'nullable|integer|between:1,100',
        ]);

        $quiz = $this->teacherService->createQuiz($request->user()->id, $validated);
        return response()->json($quiz, 201);
    }

    public function updateQuiz(Request $request, int $quizId)
    {
        $validated = $request->validate([
            'title'         => 'sometimes|required|string|max:255',
            'description'   => 'nullable|string',
            'passing_score' => 'nullable|integer|between:1,100',
        ]);

        $result = $this->teacherService->updateQuiz($request->user()->id, $quizId, $validated);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    public function deleteQuiz(Request $request, int $quizId)
    {
        $result = $this->teacherService->deleteQuiz($request->user()->id, $quizId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json(['message' => 'Quiz deleted successfully.']);
    }

    public function publishQuiz(Request $request, int $quizId)
    {
        $result = $this->teacherService->publishQuiz($request->user()->id, $quizId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json(['message' => 'Quiz published successfully.', 'quiz' => $result]);
    }

    public function unpublishQuiz(Request $request, int $quizId)
    {
        $result = $this->teacherService->unpublishQuiz($request->user()->id, $quizId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json(['message' => 'Quiz unpublished successfully.', 'quiz' => $result]);
    }

    // ─── Question Management ───────────────────────────────────

    public function addQuestion(Request $request, int $quizId)
    {
        $validated = $request->validate([
            'question_text' => 'required|string',
            'question_type' => 'required|in:multiple_choice,true_or_false,identification,matching_type',
            'correct_answer' => 'required_if:question_type,identification|nullable|string',
            'order'         => 'nullable|integer',
        ]);

        $result = $this->teacherService->addQuestion($request->user()->id, $quizId, $validated);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result, 201);
    }

    public function updateQuestion(Request $request, int $questionId)
    {
        $validated = $request->validate([
            'question_text'  => 'sometimes|required|string',
            'correct_answer' => 'nullable|string',
            'order'          => 'nullable|integer',
        ]);

        $result = $this->teacherService->updateQuestion($request->user()->id, $questionId, $validated);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    public function deleteQuestion(Request $request, int $questionId)
    {
        $result = $this->teacherService->deleteQuestion($request->user()->id, $questionId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json(['message' => 'Question deleted successfully.']);
    }

    // ─── Choice Management ─────────────────────────────────────

    public function addChoice(Request $request, int $questionId)
    {
        $validated = $request->validate([
            'choice_text' => 'required|string',
            'is_correct'  => 'required|boolean',
            'order'       => 'nullable|integer',
        ]);

        $result = $this->teacherService->addChoice($request->user()->id, $questionId, $validated);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result, 201);
    }

    public function updateChoice(Request $request, int $choiceId)
    {
        $validated = $request->validate([
            'choice_text' => 'sometimes|required|string',
            'is_correct'  => 'sometimes|required|boolean',
            'order'       => 'nullable|integer',
        ]);

        $result = $this->teacherService->updateChoice($request->user()->id, $choiceId, $validated);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    public function deleteChoice(Request $request, int $choiceId)
    {
        $result = $this->teacherService->deleteChoice($request->user()->id, $choiceId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json(['message' => 'Choice deleted successfully.']);
    }

    // ─── Matching Pair Management ──────────────────────────────

    public function addMatchingPair(Request $request, int $questionId)
    {
        $validated = $request->validate([
            'left_side'  => 'required|string',
            'right_side' => 'required|string',
            'order'      => 'nullable|integer',
        ]);

        $result = $this->teacherService->addMatchingPair($request->user()->id, $questionId, $validated);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result, 201);
    }

    public function updateMatchingPair(Request $request, int $pairId)
    {
        $validated = $request->validate([
            'left_side'  => 'sometimes|required|string',
            'right_side' => 'sometimes|required|string',
            'order'      => 'nullable|integer',
        ]);

        $result = $this->teacherService->updateMatchingPair($request->user()->id, $pairId, $validated);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    public function deleteMatchingPair(Request $request, int $pairId)
    {
        $result = $this->teacherService->deleteMatchingPair($request->user()->id, $pairId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json(['message' => 'Matching pair deleted successfully.']);
    }

    // ─── Results ───────────────────────────────────────────────

    public function getQuizResults(Request $request, int $quizId)
    {
        $result = $this->teacherService->getQuizResults($request->user()->id, $quizId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }
}