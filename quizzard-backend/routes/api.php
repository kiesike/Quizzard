<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\Admin\AdminController;
use App\Http\Controllers\API\Teacher\TeacherController;
use App\Http\Controllers\API\Student\StudentController;

Route::get('/test', function () {
    return response()->json(['message' => 'Quizzard API is working!']);
});

Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login',    [AuthController::class, 'login']);
});

Route::middleware('auth:sanctum')->group(function () {

    Route::post('/auth/logout', [AuthController::class, 'logout']);

    // Admin routes
    Route::middleware('admin')->prefix('admin')->group(function () {
        Route::get('/users',                       [AdminController::class, 'getAllUsers']);
        Route::get('/users/pending',               [AdminController::class, 'getPendingUsers']);
        Route::patch('/users/{userId}/approve',    [AdminController::class, 'approveUser']);
        Route::patch('/users/{userId}/deactivate', [AdminController::class, 'deactivateUser']);

        Route::get('/announcements',                     [AdminController::class, 'getAllAnnouncements']);
        Route::post('/announcements',                    [AdminController::class, 'createAnnouncement']);
        Route::put('/announcements/{announcementId}',    [AdminController::class, 'updateAnnouncement']);
        Route::delete('/announcements/{announcementId}', [AdminController::class, 'deleteAnnouncement']);
    });

    // Teacher routes
    Route::middleware('teacher')->prefix('teacher')->group(function () {
        Route::get('/profile', [TeacherController::class, 'getProfile']);

        // Quiz management
        Route::get('/quizzes',                        [TeacherController::class, 'getMyQuizzes']);
        Route::post('/quizzes',                       [TeacherController::class, 'createQuiz']);
        Route::get('/quizzes/{quizId}',               [TeacherController::class, 'getQuizDetail']);
        Route::put('/quizzes/{quizId}',               [TeacherController::class, 'updateQuiz']);
        Route::delete('/quizzes/{quizId}',            [TeacherController::class, 'deleteQuiz']);
        Route::patch('/quizzes/{quizId}/publish',     [TeacherController::class, 'publishQuiz']);
        Route::patch('/quizzes/{quizId}/unpublish',   [TeacherController::class, 'unpublishQuiz']);
        Route::get('/quizzes/{quizId}/results',       [TeacherController::class, 'getQuizResults']);

        // Question management
        Route::post('/quizzes/{quizId}/questions',      [TeacherController::class, 'addQuestion']);
        Route::put('/questions/{questionId}',           [TeacherController::class, 'updateQuestion']);
        Route::delete('/questions/{questionId}',        [TeacherController::class, 'deleteQuestion']);

        // Choice management
        Route::post('/questions/{questionId}/choices',  [TeacherController::class, 'addChoice']);
        Route::put('/choices/{choiceId}',               [TeacherController::class, 'updateChoice']);
        Route::delete('/choices/{choiceId}',            [TeacherController::class, 'deleteChoice']);

        // Matching pair management
        Route::post('/questions/{questionId}/pairs',    [TeacherController::class, 'addMatchingPair']);
        Route::put('/pairs/{pairId}',                   [TeacherController::class, 'updateMatchingPair']);
        Route::delete('/pairs/{pairId}',                [TeacherController::class, 'deleteMatchingPair']);
    });

    // Student routes
    Route::middleware('student')->prefix('student')->group(function () {
        Route::get('/profile',                          [StudentController::class, 'getProfile']);
        Route::get('/quizzes',                          [StudentController::class, 'getAvailableQuizzes']);
        Route::get('/quizzes/{quizId}',                 [StudentController::class, 'getQuizDetail']);
        Route::post('/quizzes/{quizId}/start',          [StudentController::class, 'startQuiz']);
        Route::post('/attempts/{attemptId}/submit',     [StudentController::class, 'submitQuiz']);
        Route::get('/attempts',                         [StudentController::class, 'getMyAttempts']);
        Route::get('/attempts/{attemptId}',             [StudentController::class, 'getAttemptDetail']);
        Route::get('/announcements',                    [StudentController::class, 'getAnnouncements']);
    });

});