<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    // The admin list used to say "Seibeduk" and "Galang Selatan" while discovery wrote "Sungai Beduk" and "Galang", so the app showed two chips for one kecamatan.
    public function up(): void
    {
        DB::table('places')
            ->whereRaw("LOWER(REPLACE(kecamatan, ' ', '')) IN ('seibeduk', 'sungaibeduk')")
            ->update(['kecamatan' => 'Sungai Beduk']);

        DB::table('places')
            ->whereRaw("LOWER(TRIM(kecamatan)) = 'galang selatan'")
            ->update(['kecamatan' => 'Galang']);
    }

    public function down(): void
    {
        // The old spellings were the mistake; nothing to restore.
    }
};
