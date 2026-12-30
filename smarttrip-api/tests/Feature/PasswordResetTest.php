<?php

namespace Tests\Feature;

use App\Mail\PasswordResetMail;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Password;
use Tests\TestCase;

class PasswordResetTest extends TestCase
{
    use RefreshDatabase;

    // --- F004: ubah password saat sudah login ---

    public function test_a_user_can_change_their_password_when_they_know_the_current_one(): void
    {
        $user = User::factory()->create(['password' => bcrypt('oldpassword123')]);
        $token = $user->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer $token")
            ->putJson('/api/auth/password', [
                'current_password' => 'oldpassword123',
                'password' => 'newpassword123',
                'password_confirmation' => 'newpassword123',
            ]);

        $response->assertOk();
        $this->postJson('/api/auth/login', [
            'email' => $user->email,
            'password' => 'newpassword123',
        ])->assertOk();
    }

    public function test_changing_password_fails_with_the_wrong_current_password(): void
    {
        $user = User::factory()->create(['password' => bcrypt('oldpassword123')]);
        $token = $user->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer $token")
            ->putJson('/api/auth/password', [
                'current_password' => 'wrong-password',
                'password' => 'newpassword123',
                'password_confirmation' => 'newpassword123',
            ]);

        $response->assertUnprocessable();
    }

    // --- F004: lupa password ---

    public function test_forgot_password_sends_a_reset_email_for_a_registered_user(): void
    {
        Mail::fake();
        User::factory()->create(['email' => 'wisatawan@example.com']);

        $response = $this->postJson('/api/auth/forgot-password', ['email' => 'wisatawan@example.com']);

        $response->assertOk();
        Mail::assertSent(PasswordResetMail::class);
    }

    public function test_forgot_password_gives_the_same_response_for_an_unregistered_email(): void
    {
        Mail::fake();

        $response = $this->postJson('/api/auth/forgot-password', ['email' => 'tidakterdaftar@example.com']);

        $response->assertOk();
        Mail::assertNotSent(PasswordResetMail::class);
    }

    public function test_clicking_the_reset_link_and_submitting_a_new_password_works(): void
    {
        Mail::fake();
        $user = User::factory()->create(['email' => 'wisatawan@example.com', 'password' => bcrypt('oldpassword123')]);

        $this->postJson('/api/auth/forgot-password', ['email' => 'wisatawan@example.com'])->assertOk();

        $url = null;
        Mail::assertSent(PasswordResetMail::class, function (PasswordResetMail $mail) use (&$url) {
            $url = $mail->resetUrl;

            return true;
        });

        $this->get($url)->assertOk();

        $query = [];
        parse_str(parse_url($url, PHP_URL_QUERY), $query);

        $this->post('/auth/reset-password', [
            'email' => $query['email'],
            'token' => $query['token'],
            'password' => 'brandnewpassword',
            'password_confirmation' => 'brandnewpassword',
        ])->assertOk();

        $this->postJson('/api/auth/login', [
            'email' => 'wisatawan@example.com',
            'password' => 'brandnewpassword',
        ])->assertOk();
    }

    public function test_the_reset_form_rejects_an_invalid_token(): void
    {
        User::factory()->create(['email' => 'wisatawan@example.com', 'password' => 'password123']);

        $this->post('/auth/reset-password', [
            'email' => 'wisatawan@example.com',
            'token' => 'not-a-real-token',
            'password' => 'brandnewpassword',
            'password_confirmation' => 'brandnewpassword',
        ])->assertOk()->assertSee('tidak valid atau sudah kedaluwarsa');

        $this->postJson('/api/auth/login', ['email' => 'wisatawan@example.com', 'password' => 'password123'])->assertOk();
    }

    public function test_the_reset_form_answers_the_same_for_an_unknown_email_and_limits_the_tries(): void
    {
        $try = fn () => $this->post('/auth/reset-password', [
            'email' => 'tidakada@example.com',
            'token' => 'not-a-real-token',
            'password' => 'brandnewpassword',
            'password_confirmation' => 'brandnewpassword',
        ]);

        $try()->assertOk()->assertSee('tidak valid atau sudah kedaluwarsa')->assertDontSee('tidak terdaftar');

        for ($attempt = 2; $attempt <= 5; $attempt++) {
            $try();
        }
        $try()->assertSessionHasErrors('email');
        $this->assertArrayNotHasKey('password_confirmation', session()->getOldInput());
    }

    /** @return string the result page after resetting through the emailed link */
    private function resetThroughLink(string $email, string $forgot = '/api/auth/forgot-password'): string
    {
        Mail::fake();
        $this->post($forgot, ['email' => $email])->assertSessionHasNoErrors();

        $url = null;
        Mail::assertSent(PasswordResetMail::class, function (PasswordResetMail $mail) use (&$url) {
            $url = $mail->resetUrl;

            return true;
        });
        parse_str(parse_url($url, PHP_URL_QUERY), $query);
        $path = parse_url($url, PHP_URL_PATH);
        $this->get($url)->assertOk()->assertSee('action="'.url($path).'"', false);

        return $this->post($path, [
            'email' => $query['email'],
            'token' => $query['token'],
            'password' => 'brandnewpassword',
            'password_confirmation' => 'brandnewpassword',
        ])->assertOk()->getContent();
    }

    public function test_an_admin_is_sent_back_to_the_admin_panel_after_resetting(): void
    {
        User::factory()->create(['email' => 'admin@example.com', 'role' => 'admin']);

        $page = $this->resetThroughLink('admin@example.com', '/admin/forgot-password');

        $this->assertStringContainsString('Masuk ke Panel Admin', $page);
        $this->assertStringContainsString(route('admin.login'), $page);
        $this->assertStringNotContainsString('Buka aplikasi SmartTrip', $page);
    }

    public function test_an_admin_password_is_only_reset_on_the_admin_side(): void
    {
        Mail::fake();
        $admin = User::factory()->create(['email' => 'admin@example.com', 'role' => 'admin', 'password' => 'oldpassword123']);

        // The app's side runs as the wisatawan database role, which may not touch an admin's password.
        $this->postJson('/api/auth/forgot-password', ['email' => 'admin@example.com'])->assertOk();
        Mail::assertNothingSent();

        $form = [
            'email' => 'admin@example.com',
            'token' => Password::createToken($admin),
            'password' => 'brandnewpassword',
            'password_confirmation' => 'brandnewpassword',
        ];
        $this->post('/auth/reset-password', $form)->assertOk()->assertSee('tidak valid atau sudah kedaluwarsa');
        $this->assertTrue(Hash::check('oldpassword123', $admin->fresh()->password));

        $this->post('/admin/reset-password', $form)->assertOk()->assertSee('Masuk ke Panel Admin');
        $this->assertTrue(Hash::check('brandnewpassword', $admin->fresh()->password));
    }

    public function test_an_admin_cannot_change_their_password_from_the_app(): void
    {
        $admin = User::factory()->create(['role' => 'admin', 'password' => 'oldpassword123']);

        $this->withToken($admin->createToken('test')->plainTextToken)->putJson('/api/auth/password', [
            'current_password' => 'oldpassword123',
            'password' => 'newpassword123',
            'password_confirmation' => 'newpassword123',
        ])->assertForbidden();

        $this->assertTrue(Hash::check('oldpassword123', $admin->fresh()->password));
    }

    public function test_a_wisatawan_who_asks_on_the_admin_page_still_gets_the_app_link(): void
    {
        User::factory()->create(['email' => 'wisatawan@example.com']);

        $page = $this->resetThroughLink('wisatawan@example.com', '/admin/forgot-password');

        $this->assertStringContainsString('Buka aplikasi SmartTrip', $page);
    }

    public function test_a_wisatawan_is_told_to_sign_in_in_the_app_after_resetting(): void
    {
        User::factory()->create(['email' => 'wisatawan@example.com']);

        $page = $this->resetThroughLink('wisatawan@example.com');

        $this->assertStringContainsString('Buka aplikasi SmartTrip', $page);
        $this->assertStringNotContainsString('Masuk ke Panel Admin', $page);
    }

    public function test_changing_the_password_logs_out_the_other_devices(): void
    {
        $user = User::factory()->create(['password' => bcrypt('oldpassword123')]);
        $current = $user->createToken('this phone')->plainTextToken;
        $user->createToken('lost phone');

        $this->withToken($current)->putJson('/api/auth/password', [
            'current_password' => 'oldpassword123',
            'password' => 'newpassword123',
            'password_confirmation' => 'newpassword123',
        ])->assertOk();

        $this->assertSame(['this phone'], $user->tokens()->pluck('name')->all());
    }

    public function test_resetting_the_password_logs_out_every_device(): void
    {
        Mail::fake();
        $user = User::factory()->create(['email' => 'wisatawan@example.com']);
        $user->createToken('lost phone');

        $this->postJson('/api/auth/forgot-password', ['email' => 'Wisatawan@Example.com'])->assertOk();

        $url = null;
        Mail::assertSent(PasswordResetMail::class, function (PasswordResetMail $mail) use (&$url) {
            $url = $mail->resetUrl;

            return true;
        });
        parse_str(parse_url($url, PHP_URL_QUERY), $query);

        $this->post('/auth/reset-password', [
            'email' => $query['email'],
            'token' => $query['token'],
            'password' => 'brandnewpassword',
            'password_confirmation' => 'brandnewpassword',
        ])->assertOk();

        $this->assertSame(0, $user->tokens()->count());
    }
}
