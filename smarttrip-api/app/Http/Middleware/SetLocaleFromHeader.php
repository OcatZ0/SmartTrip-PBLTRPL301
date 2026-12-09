<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class SetLocaleFromHeader
{
    public function handle(Request $request, Closure $next): Response
    {
        $default = config('app.locale');

        // Symfony answers the first entry when the header matches none, so the default leads the list.
        app()->setLocale($request->getPreferredLanguage(array_unique([$default, 'id', 'en'])));

        try {
            return $next($request);
        } finally {
            // setLocale also rewrites config('app.locale'), which would leak into the next request of a long-lived app or test.
            app()->setLocale($default);
        }
    }
}
