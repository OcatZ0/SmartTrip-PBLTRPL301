<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const COLUMNS = [
        'default_rating_kategori', 'default_rating_jarak', 'default_rating_anggaran', 'default_rating_rating',
    ];

    public function up(): void
    {
        // The 0-10 sliders as picked: default_weight_* keeps only their ratio, so 8, 9, 2, 7 came back as 6, 7, 2, 5.
        Schema::table('users', function (Blueprint $table) {
            foreach (self::COLUMNS as $column) {
                $table->decimal($column, 3, 1)->nullable();
            }
        });

        // users is granted per column in production; without this the app role could not save preferences after the deploy.
        if (DB::getDriverName() === 'pgsql' && DB::selectOne("select 1 from pg_roles where rolname = 'wisatawan'")) {
            DB::statement('GRANT SELECT, UPDATE ('.implode(', ', self::COLUMNS).') ON users TO wisatawan');
        }
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(self::COLUMNS);
        });
    }
};
