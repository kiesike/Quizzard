<?php

namespace App\Http\Controllers\API\Student;

use App\Http\Controllers\Controller;
use App\Services\Student\StudentService;
use Illuminate\Http\Request;

class StudentController extends Controller
{
    public function __construct(protected StudentService $studentService) {}

    // ─── Profile ───────────────────────────────────────────────

    public function getProfile(Request $request)
    {
        $student = $this->studentService->getProfile($request->user()->id);
        return response()->json($student);
    }

    // ─── Quizzes ───────────────────────────────────────────────

    public function getAvailableQuizzes(Request $request)
    {
        $quizzes = $this->studentService->getAvailableQuizzes($request->user()->id);
        return response()->json($quizzes);
    }

    public function getQuizDetail(Request $request, int $quizId)
    {
        $result = $this->studentService->getQuizDetail($quizId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    // ─── Attempts ──────────────────────────────────────────────

    public function startQuiz(Request $request, int $quizId)
    {
        $result = $this->studentService->startQuiz($request->user()->id, $quizId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result, 201);
    }

    public function submitQuiz(Request $request, int $attemptId)
    {
        $validated = $request->validate([
            'answers'                => 'required|array',
            'answers.*.question_id'  => 'required|integer',
            'answers.*.answer'       => 'nullable',
        ]);

        $result = $this->studentService->submitQuiz(
            $request->user()->id,
            $attemptId,
            $validated['answers']
        );

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    public function getMyAttempts(Request $request)
    {
        $attempts = $this->studentService->getMyAttempts($request->user()->id);
        return response()->json($attempts);
    }

    public function getAttemptDetail(Request $request, int $attemptId)
    {
        $result = $this->studentService->getAttemptDetail($request->user()->id, $attemptId);

        if (is_array($result) && isset($result['error'])) {
            return response()->json(['message' => $result['error']], $result['status']);
        }

        return response()->json($result);
    }

    // ─── Announcements ─────────────────────────────────────────

    public function getAnnouncements(Request $request)
    {
        $announcements = $this->studentService->getAnnouncements();
        return response()->json($announcements);
    }
}