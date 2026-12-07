<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    // User::email now stores lowercase; old rows follow so lookups by the lowercased input find them.
    public function up(): void
    {
        $clashes = DB::table('users')
            ->whereNull('deleted_at')
            ->selectRaw('LOWER(email) AS email_lower, COUNT(*) AS accounts')
            ->groupByRaw('LOWER(email)')
            ->havingRaw('COUNT(*) > 1')
            ->pluck('email_lower');

        // Two live accounts differing only in case hold different trips: an admin merges them by hand first.
        if ($clashes->isNotEmpty()) {
            throw new RuntimeException('Akun dengan email yang hanya beda huruf besar/kecil: '.$clashes->implode(', '));
        }

        DB::statement('UPDATE users SET email = LOWER(TRIM(email)) WHERE email <> LOWER(TRIM(email))');
        DB::statement('DELETE FROM pending_registrations WHERE email <> LOWER(email)');

        // A CHECK rather than a unique index on LOWER(email): lookups are where('email', ?), which only the plain index serves.
        if (DB::getDriverName() === 'pgsql') {
            DB::statement('ALTER TABLE users ADD CONSTRAINT users_email_lowercase CHECK (email = LOWER(email))');
        }
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::statement('ALTER TABLE users DROP CONSTRAINT users_email_lowercase');
        }
    }
};
