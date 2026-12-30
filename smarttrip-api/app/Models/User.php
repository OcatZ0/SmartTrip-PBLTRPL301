<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use App\Mail\PasswordResetMail;
use App\Services\EmailJs;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Http\Request;
use Illuminate\Notifications\Notifiable;
use Illuminate\Support\Facades\URL;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable, SoftDeletes;

    public $timestamps = false;

    /**
     * docs/prd Section 10 PK/FK naming convention: {table}_id, not `id`.
     */
    protected $primaryKey = 'users_id';

    /**
     * users.remember_token was dropped on 2026-10-18; an empty name makes the
     * guard skip it instead of writing a missing column.
     */
    protected $rememberTokenName = '';

    /**
     * What the admin database role may read: every column except google_id,
     * which the admin panel never shows. Keep in step with its column GRANT.
     */
    public const ADMIN_COLUMNS = [
        'users_id', 'name', 'email', 'email_verified_at', 'password', 'role', 'deleted_at',
        'default_weight_kategori', 'default_weight_jarak', 'default_weight_anggaran', 'default_weight_rating',
    ];

    protected static function booted(): void
    {
        // On the admin connection `select *` is refused, since google_id is not granted there.
        static::addGlobalScope('admin_columns', function ($query) {
            $admin = config('database.actor_connections.admin');

            // getQuery(), not getConnection(): the latter goes through toBase(), which applies this scope again.
            $base = $query->getQuery();

            // Also `exists (select * from users ...)` from whereHas, which PostgreSQL refuses the same way.
            $all = $base->columns === null || in_array($base->columns, [['*'], ['users.*']], true);

            if ($admin && $base->getConnection()->getName() === $admin && $all) {
                $query->select(array_map(fn ($column) => $query->qualifyColumn($column), self::ADMIN_COLUMNS));
            }
        });
    }

    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
        'google_id',
        'email_verified_at',
        'default_weight_kategori',
        'default_weight_jarak',
        'default_weight_anggaran',
        'default_weight_rating',
        'default_rating_kategori',
        'default_rating_jarak',
        'default_rating_anggaran',
        'default_rating_rating',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
    ];

    /**
     * The only fields a user's JSON carries (login, Google login, /api/user):
     * what the app reads. New columns stay private unless added here.
     */
    protected $visible = ['users_id', 'name', 'email', 'role', 'has_password', 'has_interests'];

    /**
     * has_password lets the app tell a Google-only account, which sets its
     * first password without a current one.
     *
     * @var list<string>
     */
    protected $appends = ['has_password'];

    // PostgreSQL compares text case-sensitively, so Andi@Gmail.com and andi@gmail.com would be two accounts.
    protected function email(): Attribute
    {
        return Attribute::set(fn (?string $value) => self::normalizeEmail($value));
    }

    public static function normalizeEmail(?string $email): ?string
    {
        return $email === null ? null : mb_strtolower(trim($email));
    }

    /**
     * Lowercases the request's email before it is validated or looked up, so
     * every login, reset and invite finds the stored (lowercase) address.
     */
    public static function normalizeRequestEmail(Request $request): void
    {
        if ($request->has('email')) {
            $request->merge(['email' => self::normalizeEmail((string) $request->input('email'))]);
        }
    }

    protected function hasPassword(): Attribute
    {
        return Attribute::get(fn () => $this->password !== null);
    }

    /**
     * Whether the user has picked default interests; the app shows the Pilih
     * Minat screen until they have. Appended only to the account responses
     * (withAccountFlags), so a list of users does not run a query per user.
     */
    protected function hasInterests(): Attribute
    {
        return Attribute::get(fn () => $this->defaultInterestCategories()->exists());
    }

    /**
     * The user as the app's account responses send it (login, Google login,
     * GET /api/user).
     */
    public function withAccountFlags(): static
    {
        return $this->append('has_interests');
    }

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'deleted_at' => 'datetime',
            'password' => 'hashed',
            'default_weight_kategori' => 'decimal:3',
            'default_weight_jarak' => 'decimal:3',
            'default_weight_anggaran' => 'decimal:3',
            'default_weight_rating' => 'decimal:3',
            'default_rating_kategori' => 'float',
            'default_rating_jarak' => 'float',
            'default_rating_anggaran' => 'float',
            'default_rating_rating' => 'float',
        ];
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }

    public function defaultInterestCategories(): BelongsToMany
    {
        return $this->belongsToMany(
            Category::class,
            'user_default_interest_category',
            'users_id',
            'categories_id'
        );
    }

    /**
     * Soft-deleted places drop out through Place's SoftDeletes scope, and
     * come back if the admin restores them.
     */
    public function wishlistPlaces(): BelongsToMany
    {
        return $this->belongsToMany(Place::class, 'user_wishlist_place', 'users_id', 'places_id')
            ->withPivot('added_at');
    }

    public function trips(): HasMany
    {
        return $this->hasMany(Trip::class, 'users_id');
    }

    public function sharedTrips(): BelongsToMany
    {
        return $this->belongsToMany(Trip::class, 'trip_viewers', 'users_id', 'trips_id')
            ->withPivot('added_at');
    }

    /**
     * F004 (lupa password): default Laravel notification links to a
     * `password.reset` web route this app doesn't have (no SPA frontend) -
     * point it at our own reset form instead (see AuthController).
     */
    public function sendPasswordResetNotification($token): void
    {
        $url = URL::route($this->isAdmin() ? 'admin.password.reset' : 'auth.reset-password.form', [
            'email' => $this->email,
            'token' => $token,
        ]);

        // The reply never says whether the email exists, so a failed send is
        // only logged (EmailJs::deliver), not reported to the requester.
        EmailJs::deliver($this->email, new PasswordResetMail($url), [
            'subject' => 'Atur Ulang Kata Sandi - SmartTrip',
            'heading' => 'Atur ulang kata sandi',
            'message' => 'Kami menerima permintaan atur ulang kata sandi untuk akun SmartTrip Anda. Tekan tombol di bawah ini untuk membuat kata sandi baru.',
            'action_label' => 'Buat Kata Sandi Baru',
            'action_url' => $url,
            'note' => 'Tautan ini berlaku selama 60 menit. Abaikan email ini jika Anda tidak meminta atur ulang kata sandi; kata sandi Anda tidak akan berubah.',
        ]);
    }
}
