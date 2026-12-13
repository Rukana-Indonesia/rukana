<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Akun yang belum diverifikasi RT hanya boleh melihat profilnya sendiri.
 * Akun dengan kata sandi sementara (dibuat operator atau hasil reset) harus
 * menggantinya lewat PUT /api/auth/password sebelum memakai fitur lain.
 */
class EnsureUserIsActive
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if (! $user?->isActive()) {
            return response()->json([
                'message' => 'Akun Anda belum aktif. Tunggu verifikasi dari pengurus RT.',
                'code' => 'account_not_active',
            ], Response::HTTP_FORBIDDEN);
        }

        if ($user->must_change_password) {
            return response()->json([
                'message' => 'Ganti kata sandi sementara Anda terlebih dahulu.',
                'code' => 'password_change_required',
            ], Response::HTTP_FORBIDDEN);
        }

        return $next($request);
    }
}
