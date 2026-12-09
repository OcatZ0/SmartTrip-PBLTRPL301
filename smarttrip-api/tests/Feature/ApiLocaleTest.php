<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ApiLocaleTest extends TestCase
{
    use RefreshDatabase;

    private function wrongPasswordLogin(array $headers = [])
    {
        return $this->withHeaders($headers)->postJson('/api/auth/login', [
            'email' => 'wisatawan@example.com',
            'password' => 'wrong-password',
        ]);
    }

    public function test_a_wrong_password_is_answered_in_english_when_the_app_asks_for_english(): void
    {
        User::factory()->create(['email' => 'wisatawan@example.com']);

        $this->wrongPasswordLogin(['Accept-Language' => 'en'])
            ->assertUnprocessable()
            ->assertJsonPath('errors.email.0', 'Incorrect email or password.');

        // The next request without the header must not inherit English.
        $this->flushHeaders();
        $this->wrongPasswordLogin()
            ->assertUnprocessable()
            ->assertJsonPath('errors.email.0', 'Email atau kata sandi salah.');
    }

    public function test_built_in_validation_messages_are_indonesian_by_default(): void
    {
        $this->postJson('/api/auth/login', ['password' => 'secret123'])
            ->assertUnprocessable()
            ->assertJsonPath('errors.email.0', 'Kolom email wajib diisi.');
    }

    public function test_built_in_validation_messages_are_english_when_the_app_asks_for_english(): void
    {
        $this->withHeaders(['Accept-Language' => 'en'])
            ->postJson('/api/auth/login', ['password' => 'secret123'])
            ->assertUnprocessable()
            ->assertJsonPath('errors.email.0', 'The email field is required.');
    }

    public function test_an_unsupported_language_falls_back_to_indonesian(): void
    {
        User::factory()->create(['email' => 'wisatawan@example.com']);

        $this->wrongPasswordLogin(['Accept-Language' => 'fr'])
            ->assertUnprocessable()
            ->assertJsonPath('errors.email.0', 'Email atau kata sandi salah.');
    }
}
