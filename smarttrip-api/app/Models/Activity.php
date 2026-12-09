<?php

namespace App\Models;

use Illuminate\Support\Str;
use Spatie\Activitylog\Models\Activity as SpatieActivity;
use Throwable;

/**
 * activity_log has no updated_at (an entry is never edited); set as
 * activitylog.activity_model so the package stops writing it.
 */
class Activity extends SpatieActivity
{
    public const UPDATED_AT = null;

    /** log_name of the authentication and access events, apart from data changes. */
    public const SECURITY_LOG = 'security';

    /**
     * Data changes logged by LogsActivity carry no request context, so add
     * where (route, method, ip_address, request_id) and the result. Artisan
     * commands and queue jobs have no request and are marked as console.
     */
    protected static function booted(): void
    {
        static::creating(function (self $activity) {
            if ($activity->log_name === self::SECURITY_LOG) {
                return;
            }

            $request = request();
            $where = app()->runningInConsole() && ! app()->runningUnitTests()
                ? ['route' => 'console']
                : [
                    'route' => $request->path(),
                    'method' => $request->method(),
                    'ip_address' => $request->ip(),
                    'request_id' => $request->header('X-Request-ID'),
                ];

            $activity->properties = collect($activity->properties)->merge($where)->put('result', 'SUCCESS');
        });
    }

    /**
     * Audit trail for a security event (LOGIN_SUCCESS, LOGIN_FAILED,
     * UNAUTHORIZED_ACTION): who (causer), what (event), when (created_at),
     * where (route, method, ip_address, request_id) and the result. Never
     * pass a password or token in $details.
     */
    public static function recordSecurityEvent(string $event, ?User $causer, string $result, int $statusCode, array $details = []): void
    {
        $request = request();

        try {
            $logger = activity(self::SECURITY_LOG);
            // Without an explicit causer the package falls back to whoever is
            // logged in, which is wrong for a failed login.
            $causer ? $logger->causedBy($causer) : $logger->causedByAnonymous();

            $logger
                ->event($event)
                ->withProperties([
                    'result' => $result,
                    'status_code' => $statusCode,
                    'route' => $request->path(),
                    'method' => $request->method(),
                    'ip_address' => $request->ip(),
                    'request_id' => $request->header('X-Request-ID'),
                    ...$details,
                ])
                ->log($event);
        } catch (Throwable $e) {
            // A missing audit row must not turn a login or a 403 into a 500.
            report($e);
        }
    }

    /** "mu***@gmail.com": enough to spot repeated attempts without storing the address. */
    public static function maskEmail(?string $email): ?string
    {
        if (! $email || ! str_contains($email, '@')) {
            return null;
        }

        [$name, $domain] = explode('@', Str::lower($email), 2);

        return Str::substr($name, 0, 2).'***@'.$domain;
    }
}
