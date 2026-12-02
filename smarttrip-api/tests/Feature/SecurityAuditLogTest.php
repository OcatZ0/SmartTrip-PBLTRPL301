<?php

namespace Tests\Feature;

use App\Models\Activity;
use App\Models\Trip;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SecurityAuditLogTest extends TestCase
{
    use RefreshDatabase;

    private function securityEvents()
    {
        return Activity::where('log_name', Activity::SECURITY_LOG)->orderBy('id')->get();
    }

    public function test_an_app_login_records_success_and_failure_without_the_password(): void
    {
        $user = User::factory()->create(['email' => 'budi@example.com', 'password' => 'rahasia-123']);

        $this->postJson('/api/auth/login', ['email' => 'budi@example.com', 'password' => 'rahasia-123'])->assertOk();
        $this->postJson('/api/auth/login', ['email' => 'budi@example.com', 'password' => 'salah-sekali'])->assertUnprocessable();

        [$success, $failure] = $this->securityEvents();

        $this->assertSame('LOGIN_SUCCESS', $success->event);
        $this->assertSame($user->users_id, $success->causer_id);
        $this->assertSame('SUCCESS', $success->properties['result']);
        $this->assertSame('api/auth/login', $success->properties['route']);

        $this->assertSame('LOGIN_FAILED', $failure->event);
        $this->assertNull($failure->causer_id);
        $this->assertSame('FAILURE', $failure->properties['result']);
        $this->assertSame('bu***@example.com', $failure->properties['email']);

        $stored = Activity::all()->toJson();
        $this->assertStringNotContainsString('salah-sekali', $stored);
        $this->assertStringNotContainsString('rahasia-123', $stored);
    }

    public function test_an_admin_panel_login_is_recorded_too(): void
    {
        $admin = User::factory()->create(['role' => 'admin', 'password' => 'rahasia-123']);

        $this->post(route('admin.login.attempt'), ['email' => $admin->email, 'password' => 'rahasia-123']);

        $this->assertSame('LOGIN_SUCCESS', $this->securityEvents()->sole()->event);
        $this->assertSame('admin/login', $this->securityEvents()->sole()->properties['route']);
    }

    public function test_a_denied_request_is_recorded_with_who_tried_it(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();
        $trip = Trip::create([
            'users_id' => $owner->users_id, 'title' => 'Trip', 'num_days' => 2,
            'budget_total' => 500000, 'start_date' => now()->addWeek()->toDateString(),
        ]);

        $this->actingAs($other)->getJson("/api/trips/{$trip->trips_id}")->assertForbidden();

        $denied = $this->securityEvents()->sole();
        $this->assertSame('UNAUTHORIZED_ACTION', $denied->event);
        $this->assertSame($other->users_id, $denied->causer_id);
        $this->assertSame('DENIED', $denied->properties['result']);
        $this->assertSame(403, $denied->properties['status_code']);
        $this->assertSame("api/trips/{$trip->trips_id}", $denied->properties['route']);
    }

    public function test_the_admin_panel_rejecting_a_regular_user_is_recorded(): void
    {
        $user = User::factory()->create(['role' => 'wisatawan']);

        $this->actingAs($user)->get('/admin/dashboard')->assertForbidden();

        $this->assertSame($user->users_id, $this->securityEvents()->sole()->causer_id);
    }
}
