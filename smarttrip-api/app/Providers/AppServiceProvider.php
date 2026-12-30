<?php

namespace App\Providers;

use App\Models\Activity;
use Illuminate\Auth\Events\Failed;
use Illuminate\Auth\Events\Login;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Str;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Postgres rejects a non-numeric id with a query error (500); a
        // numeric-only parameter turns /places/abc into a plain 404.
        Route::pattern('place', '[0-9]+');

        $this->configureAuthRateLimits();
        $this->auditLogins();
    }

    /**
     * Email+password logins of the app and the admin panel both go through
     * Auth::attempt, which fires these events. The submitted password is
     * never logged; a failed email is stored masked.
     */
    private function auditLogins(): void
    {
        Event::listen(Login::class, function (Login $event) {
            Activity::recordSecurityEvent('LOGIN_SUCCESS', $event->user, 'SUCCESS', 200);
        });

        Event::listen(Failed::class, function (Failed $event) {
            Activity::recordSecurityEvent('LOGIN_FAILED', null, 'FAILURE', 422, [
                'email' => Activity::maskEmail($event->credentials['email'] ?? null),
            ]);
        });
    }

    /**
     * Per email+IP so one account can't be brute-forced, plus a looser per-IP
     * cap so a campus NAT shared by a whole class still works.
     */
    private function configureAuthRateLimits(): void
    {
        $tooMany = function (Request $request, array $headers) {
            $minutes = (int) ceil(((int) ($headers['Retry-After'] ?? 60)) / 60);
            $message = __('Terlalu banyak percobaan. Coba lagi dalam :minutes menit.', ['minutes' => $minutes]);

            if ($request->expectsJson() || $request->is('api/*')) {
                return response()->json(['message' => $message, 'errors' => ['email' => [$message]]], 429, $headers);
            }

            return back()->withErrors(['email' => $message])->withInput($request->except('password', 'password_confirmation'));
        };

        $emailKey = fn (Request $request) => Str::lower((string) $request->input('email'));

        RateLimiter::for('login', fn (Request $request) => [
            Limit::perMinute(5)->by('login:'.$emailKey($request).'|'.$request->ip())->response($tooMany),
            Limit::perMinute(20)->by('login-ip:'.$request->ip())->response($tooMany),
        ]);

        // Per IP only: the email is unknown until Google has checked the token,
        // and each request makes the server call Google.
        RateLimiter::for('google-login', fn (Request $request) => Limit::perMinute(20)
            ->by('google-login:'.$request->ip())
            ->response($tooMany));

        // Every request here sends an email through EmailJS, whose monthly
        // quota is shared by every user.
        RateLimiter::for('auth-email', fn (Request $request) => [
            Limit::perHour(3)->by('auth-email:'.$emailKey($request))->response($tooMany),
            Limit::perHour(20)->by('auth-email-ip:'.$request->ip())->response($tooMany),
        ]);

        // Trip invites email other people, so one account cannot flood
        // inboxes or the shared EmailJS quota.
        RateLimiter::for('invite-email', fn (Request $request) => Limit::perHour(10)
            ->by('invite-email:'.$request->user()?->getAuthIdentifier())
            ->response($tooMany));

        // Generating, swapping and moving a day's points call OpenRouteService,
        // whose free plan allows 40 requests a minute for the whole server.
        RateLimiter::for('routes', fn (Request $request) => Limit::perMinute(10)
            ->by('routes:'.($request->user()?->getAuthIdentifier() ?? $request->ip()))
            ->response(fn (Request $request, array $headers) => response()->json(
                ['message' => __('Terlalu banyak permintaan rute. Coba lagi dalam 1 menit.')],
                429,
                $headers,
            )));
    }
}
