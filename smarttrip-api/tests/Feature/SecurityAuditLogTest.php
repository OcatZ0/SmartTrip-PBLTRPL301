<?php

namespace Tests\Feature;

use App\Models\Activity;
use App\Models\Place;
use App\Models\Trip;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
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

    public function test_a_regular_user_at_the_admin_login_is_denied_without_a_login_success(): void
    {
        $user = User::factory()->create(['role' => 'user', 'password' => 'rahasia-123']);

        $this->post(route('admin.login.attempt'), ['email' => $user->email, 'password' => 'rahasia-123']);

        $this->assertGuest();
        $this->assertNotContains('LOGIN_SUCCESS', $this->securityEvents()->pluck('event'));
        $denied = $this->securityEvents()->firstWhere('event', 'UNAUTHORIZED_ACTION');
        $this->assertSame($user->users_id, $denied->causer_id);
        $this->assertSame('DENIED', $denied->properties['result']);
        $this->assertSame('admin/login', $denied->properties['route']);
    }

    public function test_a_google_login_is_recorded_on_success_and_failure(): void
    {
        config(['services.google.client_id' => 'test-client-id']);
        Http::fake(['oauth2.googleapis.com/*' => Http::sequence()
            ->push(['aud' => 'test-client-id', 'sub' => 'g-1', 'email' => 'budi@example.com', 'email_verified' => 'true'])
            ->push(['aud' => 'app-lain', 'sub' => 'g-2', 'email' => 'rina@example.com', 'email_verified' => 'true'])]);

        $this->postJson('/api/auth/google', ['id_token' => 'fake-token'])->assertOk();
        $this->postJson('/api/auth/google', ['id_token' => 'fake-token'])->assertUnprocessable();

        [$success, $failure] = $this->securityEvents();
        $this->assertSame('LOGIN_SUCCESS', $success->event);
        $this->assertSame(User::where('email', 'budi@example.com')->value('users_id'), $success->causer_id);
        $this->assertSame('google', $success->properties['provider']);
        $this->assertSame('LOGIN_FAILED', $failure->event);
        $this->assertSame('ri***@example.com', $failure->properties['email']);
    }

    public function test_a_data_change_records_where_it_came_from_and_the_result(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $place = Place::create([
            'name' => 'Pantai Melur', 'type' => 'attraction', 'lat' => 1.15, 'lng' => 104.05,
            'address' => 'Nongsa, Batam', 'source' => 'manual',
        ]);

        $this->actingAs($admin)->delete("/admin/places/{$place->places_id}", [], ['X-Request-ID' => 'req-hapus']);

        $deleted = Activity::where('event', 'deleted')->sole();
        $this->assertSame($admin->users_id, $deleted->causer_id);
        $this->assertSame("admin/places/{$place->places_id}", $deleted->properties['route']);
        $this->assertSame('DELETE', $deleted->properties['method']);
        $this->assertSame('req-hapus', $deleted->properties['request_id']);
        $this->assertSame('SUCCESS', $deleted->properties['result']);
    }

    public function test_the_admin_connection_reads_users_without_google_id(): void
    {
        $this->assertStringContainsString('select *', User::query()->toSql());

        config(['database.actor_connections.admin' => config('database.default')]);
        $user = User::factory()->create(['google_id' => 'g-rahasia']);
        $sql = User::query()->toSql();

        $this->assertStringNotContainsString('google_id', $sql);
        $this->assertStringNotContainsString('*', $sql);
        $this->assertSame($user->email, User::find($user->users_id)->email);
        $this->assertNull(User::find($user->users_id)->google_id);
    }

    public function test_the_admin_panel_rejecting_a_regular_user_is_recorded(): void
    {
        $user = User::factory()->create(['role' => 'wisatawan']);

        $this->actingAs($user)->get('/admin/dashboard')->assertForbidden();

        $this->assertSame($user->users_id, $this->securityEvents()->sole()->causer_id);
    }
}
