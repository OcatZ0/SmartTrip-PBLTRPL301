<?php

namespace Tests\Feature;

use App\Http\Middleware\UseActorDatabaseConnection;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class UseActorDatabaseConnectionTest extends TestCase
{
    public function test_the_app_and_its_email_pages_run_as_wisatawan_and_the_panel_as_admin(): void
    {
        config(['database.actor_connections' => ['admin' => 'admin_conn', 'wisatawan' => 'wisatawan_conn']]);
        $default = DB::getDefaultConnection();

        try {
            foreach (['/api/trips' => 'wisatawan_conn', '/auth/reset-password' => 'wisatawan_conn', '/admin/dashboard' => 'admin_conn', '/admin/reset-password' => 'admin_conn'] as $path => $expected) {
                $used = (new UseActorDatabaseConnection)
                    ->handle(Request::create($path), fn () => response(DB::getDefaultConnection()))
                    ->getContent();

                $this->assertSame($expected, $used, $path);
            }
        } finally {
            DB::setDefaultConnection($default);
        }
    }
}
