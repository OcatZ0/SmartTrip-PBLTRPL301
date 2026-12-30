<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\RegistrationVerificationMail;
use App\Models\Activity;
use App\Models\User;
use App\Services\EmailJs;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Knuckles\Scribe\Attributes\Endpoint;
use Knuckles\Scribe\Attributes\Group;
use Knuckles\Scribe\Attributes\Unauthenticated;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * F001-F004: registrasi (dengan verifikasi email), login (email/password +
 * Google), logout.
 *
 * Alur registrasi/linking (lihat percakapan desain):
 * - Registrasi manual TIDAK langsung membuat/mengubah baris `users`. Ia
 *   menyimpan permintaan ke `pending_registrations` dan mengirim link
 *   verifikasi. Baris `users` baru dibuat/diperbarui setelah link diklik
 *   (lihat verifyRegistration).
 * - Email yang sudah punya akun ditolak, termasuk akun Google-only: link
 *   verifikasi hanya membuktikan siapa pemilik inbox, bukan siapa yang
 *   memilih password-nya. Akun Google membuat password lewat Profil atau
 *   Lupa kata sandi, di mana pemilik inbox sendiri yang mengetiknya.
 * - Login Google yang menemukan email dengan akun ter-verifikasi (dari
 *   alur manual di atas) langsung menautkan google_id tanpa verifikasi
 *   tambahan, karena kepemilikan email itu sudah dibuktikan sebelumnya.
 */
#[Group('Autentikasi', 'Daftar, masuk, dan kelola kata sandi akun wisatawan. Login, daftar, dan lupa kata sandi dibatasi jumlah percobaannya.')]
class AuthController extends Controller
{
    private const VERIFICATION_MINUTES = 60;

    #[Endpoint('Daftar akun', 'Menyimpan pendaftaran dan mengirim email verifikasi; akun aktif setelah link di email diklik. Maksimal 3 email per alamat per jam.')]
    #[Unauthenticated]
    public function register(Request $request)
    {
        User::normalizeRequestEmail($request);

        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'string', 'email', 'max:255'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        $existing = User::where('email', $data['email'])->first();

        if ($existing) {
            throw ValidationException::withMessages([
                'email' => [$existing->password !== null
                    ? __('Email ini sudah terdaftar. Silakan login.')
                    : __('Email ini sudah terdaftar lewat Google. Masuk dengan Google, atau buat kata sandi lewat Lupa kata sandi.')],
            ]);
        }

        $token = Str::random(64);

        DB::table('pending_registrations')->updateOrInsert(
            ['email' => $data['email']],
            [
                'name' => $data['name'],
                'password' => Hash::make($data['password']),
                'token' => hash('sha256', $token),
                'created_at' => now(),
            ]
        );

        $verificationUrl = URL::route('auth.verify-registration', ['email' => $data['email'], 'token' => $token]);

        $sent = EmailJs::deliver($data['email'], new RegistrationVerificationMail($verificationUrl), [
            'subject' => 'Verifikasi Akun SmartTrip',
            'heading' => 'Satu langkah lagi',
            'message' => "Halo {$data['name']}, terima kasih sudah mendaftar di SmartTrip Batam. Tekan tombol di bawah ini untuk memverifikasi email dan mengaktifkan akun Anda.",
            'action_label' => 'Verifikasi Email',
            'action_url' => $verificationUrl,
            'note' => 'Tautan ini berlaku selama 60 menit. Abaikan email ini jika Anda tidak merasa mendaftar di SmartTrip.',
        ]);

        if (! $sent) {
            return response()->json([
                'message' => __('Email verifikasi gagal dikirim. Coba daftar lagi beberapa saat lagi.'),
            ], 503);
        }

        return response()->json([
            'message' => __('Silakan cek email Anda untuk verifikasi akun.'),
        ], 202);
    }

    public function verifyRegistration(Request $request)
    {
        $email = User::normalizeEmail((string) $request->query('email'));
        $token = (string) $request->query('token');

        $pending = DB::table('pending_registrations')->where('email', $email)->first();

        $failure = fn (string $message) => view('emails.verification-result', [
            'success' => false,
            'message' => $message,
        ]);

        if (! $pending || ! hash_equals($pending->token, hash('sha256', $token))) {
            return $failure('Tautan verifikasi tidak valid.');
        }

        if (Carbon::parse($pending->created_at)->lt(now()->subMinutes(self::VERIFICATION_MINUTES))) {
            DB::table('pending_registrations')->where('email', $email)->delete();

            return $failure('Tautan verifikasi sudah kedaluwarsa. Silakan daftar ulang.');
        }

        DB::table('pending_registrations')->where('email', $email)->delete();

        // The account was made after this link was sent (e.g. with Google). The link's password may be someone else's.
        if (User::where('email', $email)->exists()) {
            return $failure('Akun ini sudah terdaftar. Silakan login di aplikasi.');
        }

        User::create([
            'name' => $pending->name,
            'email' => $email,
            'password' => $pending->password,
            'email_verified_at' => now(),
        ]);

        return view('emails.verification-result', [
            'success' => true,
            'message' => 'Akun berhasil diverifikasi. Silakan login di aplikasi.',
        ]);
    }

    #[Endpoint('Masuk dengan email', 'Mengembalikan token Sanctum untuk header Authorization: Bearer. Maksimal 5 percobaan per menit per email.')]
    #[Unauthenticated]
    public function login(Request $request)
    {
        User::normalizeRequestEmail($request);

        $credentials = $request->validate([
            'email' => ['required', 'string', 'email'],
            'password' => ['required', 'string'],
        ]);

        // Guard explicit di sini (bukan default guard ambient) - middleware
        // auth:sanctum di request lain bisa mengubah default guard lewat
        // Auth::shouldUse(), jadi jangan bergantung padanya.
        if (! Auth::guard('web')->attempt($credentials)) {
            throw ValidationException::withMessages([
                'email' => [__('Email atau kata sandi salah.')],
            ]);
        }

        $user = User::where('email', $credentials['email'])->firstOrFail();

        return response()->json([
            'user' => $user->withAccountFlags(),
            'token' => $user->createToken('mobile')->plainTextToken,
        ]);
    }

    #[Endpoint('Masuk dengan Google', 'Menerima id_token dari Google Sign-In (email harus sudah diverifikasi Google) dan mengembalikan token Sanctum.')]
    #[Unauthenticated]
    public function loginWithGoogle(Request $request)
    {
        $data = $request->validate([
            'id_token' => ['required', 'string'],
        ]);

        $response = Http::get('https://oauth2.googleapis.com/tokeninfo', [
            'id_token' => $data['id_token'],
        ]);

        // Google sign-in does not go through Auth::attempt, so its result is logged here.
        $refuse = function (?string $email = null) {
            Activity::recordSecurityEvent('LOGIN_FAILED', null, 'FAILURE', 422, [
                'provider' => 'google',
                'email' => Activity::maskEmail($email),
            ]);

            return ValidationException::withMessages([
                'id_token' => [__('Token Google tidak valid.')],
            ]);
        };

        if ($response->failed()) {
            throw $refuse();
        }

        $payload = $response->json();

        // GOOGLE_CLIENT_ID boleh berisi beberapa Web client ID dipisah koma,
        // supaya build dengan client ID berbeda tetap bisa login.
        $clientIds = array_filter(array_map('trim', explode(',', (string) config('services.google.client_id'))));

        // Linking by email below is only safe when Google proved the inbox;
        // a Google account can carry someone else's address unverified.
        $emailVerified = filter_var($payload['email_verified'] ?? false, FILTER_VALIDATE_BOOLEAN);

        if (! in_array($payload['aud'] ?? null, $clientIds, true) || ! $emailVerified || empty($payload['sub']) || empty($payload['email'])) {
            throw $refuse($payload['email'] ?? null);
        }

        $googleId = $payload['sub'];
        $email = User::normalizeEmail($payload['email']);
        $name = $payload['name'] ?? $email;

        $user = User::where('google_id', $googleId)->first();

        if (! $user) {
            $user = User::where('email', $email)->first();

            if ($user) {
                // Email sudah terdaftar (manual atau sudah terverifikasi
                // sebelumnya) - tautkan google_id, tidak perlu verifikasi
                // tambahan karena Google sendiri sudah memverifikasi email.
                $user->forceFill([
                    'google_id' => $googleId,
                    'email_verified_at' => $user->email_verified_at ?? now(),
                ])->save();
            } else {
                $user = User::create([
                    'name' => $name,
                    'email' => $email,
                    'google_id' => $googleId,
                    'password' => null,
                    'email_verified_at' => now(),
                ]);
            }
        }

        Activity::recordSecurityEvent('LOGIN_SUCCESS', $user, 'SUCCESS', 200, ['provider' => 'google']);

        return response()->json([
            'user' => $user->withAccountFlags(),
            'token' => $user->createToken('mobile')->plainTextToken,
        ]);
    }

    /**
     * F004 - ubah password saat sudah login. Kalau user belum pernah punya
     * password (akun Google-only), current_password tidak diwajibkan -
     * token Sanctum yang dipakai untuk sampai ke sini sudah membuktikan
     * identitasnya.
     */
    #[Endpoint('Ubah kata sandi', 'Akun Google yang belum punya kata sandi tidak perlu mengisi current_password.')]
    public function changePassword(Request $request)
    {
        $user = $request->user();
        // The app's database role is refused an admin's password; without this the database error would be a 500.
        abort_if($user->isAdmin(), 403, __('Kata sandi akun admin hanya bisa diubah lewat "Lupa kata sandi" di panel admin.'));

        $rules = [
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ];

        if ($user->password !== null) {
            $rules['current_password'] = ['required', 'string'];
        }

        $data = $request->validate($rules);

        if ($user->password !== null && ! Hash::check($data['current_password'], $user->password)) {
            throw ValidationException::withMessages([
                'current_password' => [__('Kata sandi saat ini salah.')],
            ]);
        }

        $user->forceFill(['password' => $data['password']])->save();
        // Other devices are logged out; this one keeps its token (a cookie session has none to keep).
        $currentToken = $user->currentAccessToken();
        $user->tokens()
            ->when($currentToken instanceof PersonalAccessToken, fn ($tokens) => $tokens->whereKeyNot($currentToken->getKey()))
            ->delete();

        return response()->json(['message' => __('Kata sandi berhasil diubah.')]);
    }

    /**
     * F004 - lupa password (juga jadi jalur alternatif "atur password
     * pertama kali" untuk akun Google-only, karena email link membuktikan
     * kepemilikan inbox sama seperti alur registrasi). Selalu balas pesan
     * yang sama supaya endpoint ini tidak bisa dipakai mengecek email mana
     * yang terdaftar.
     */
    #[Endpoint('Lupa kata sandi', 'Mengirim link atur ulang kata sandi ke email. Balasannya selalu sama, email terdaftar atau tidak.')]
    #[Unauthenticated]
    public function forgotPassword(Request $request)
    {
        User::normalizeRequestEmail($request);
        $request->validate(['email' => ['required', 'string', 'email']]);

        // An admin asks for the link in the admin panel; here their email gets the same answer as an unknown one.
        Password::sendResetLink([...$request->only('email'), 'role' => 'user']);

        return response()->json([
            'message' => __('Jika email terdaftar, tautan atur ulang kata sandi telah dikirim.'),
        ]);
    }

    public function showResetPasswordForm(Request $request)
    {
        return view('auth.reset-password-form', [
            'email' => $request->query('email'),
            'token' => $request->query('token'),
        ]);
    }

    public function submitResetPasswordForm(Request $request)
    {
        User::normalizeRequestEmail($request);

        $data = $request->validate([
            'email' => ['required', 'string', 'email'],
            'token' => ['required', 'string'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        $resetUser = null;
        // /admin/reset-password runs as the admin database role, /auth/reset-password as wisatawan: each resets only its own accounts.
        $data['role'] = $request->is('admin/*') ? 'admin' : 'user';
        $status = Password::reset($data, function (User $user, string $password) use (&$resetUser) {
            $user->forceFill(['password' => $password])->save();
            // A reset is how someone takes an account back: phones still logged in lose access.
            $user->tokens()->delete();
            $resetUser = $user;
        });

        // Admins (panel login) and wisatawan (mobile app) share this page, so
        // the next step depends on who just reset.
        return view('auth.reset-password-result', [
            'success' => $status === Password::PASSWORD_RESET,
            'message' => $this->passwordStatusMessage($status),
            'isAdmin' => $resetUser?->isAdmin() ?? false,
        ]);
    }

    private function passwordStatusMessage(string $status): string
    {
        return match ($status) {
            Password::PASSWORD_RESET => 'Kata sandi berhasil diubah. Silakan login di aplikasi.',
            // An unknown email gets the same answer, so the form cannot tell who has an account.
            Password::INVALID_TOKEN, Password::INVALID_USER => 'Tautan atur ulang kata sandi tidak valid atau sudah kedaluwarsa.',
            default => 'Gagal mengatur ulang kata sandi.',
        };
    }

    #[Endpoint('Keluar', 'Mencabut token yang sedang dipakai.')]
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Logged out.']);
    }
}
