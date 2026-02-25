<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserIsTeacher
{
    public function handle(Request $request, Closure $next): Response
    {
        if (!$request->user() || $request->user()->role !== 'teacher') {
            return response()->json([
                'message' => 'Forbidden. Teacher access only.',
            ], 403);
        }

        return $next($request);
    }
}