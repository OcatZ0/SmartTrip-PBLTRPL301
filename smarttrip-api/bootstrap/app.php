<?php

use App\Http\Middleware\EnsureUserIsAdmin;
use App\Http\Middleware\SetLocaleFromHeader;
use App\Http\Middleware\UseActorDatabaseConnection;
use App\Models\Activity;
use Illuminate\Foundation\Application;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Must run before auth/sanctum resolve the user, so the lookup itself
        // already goes through the actor's connection.
        $middleware->prepend(UseActorDatabaseConnection::class);

        // The mobile app sends Accept-Language so API messages follow its language.
        $middleware->api(prepend: [SetLocaleFromHeader::class]);

        $middleware->alias([
            'admin' => EnsureUserIsAdmin::class,
        ]);

        $middleware->redirectGuestsTo(fn () => route('admin.login'));
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Audit every denied request (policy, abort(403), admin middleware),
        // then let Laravel render the 403 as usual.
        $exceptions->render(function (HttpExceptionInterface $e, Request $request) {
            if ($e->getStatusCode() === 403) {
                Activity::recordSecurityEvent('UNAUTHORIZED_ACTION', $request->user(), 'DENIED', 403);
            }

            return null;
        });
    })->create();
