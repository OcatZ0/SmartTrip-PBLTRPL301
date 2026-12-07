<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // PostgreSQL does not index foreign keys by itself, and no composite index starts with these columns.
    public function up(): void
    {
        Schema::table('trips', fn (Blueprint $table) => $table->index('users_id'));
        Schema::table('trip_viewers', fn (Blueprint $table) => $table->index('users_id'));
        Schema::table('place_reviews', fn (Blueprint $table) => $table->index('places_id'));
    }

    public function down(): void
    {
        Schema::table('trips', fn (Blueprint $table) => $table->dropIndex(['users_id']));
        Schema::table('trip_viewers', fn (Blueprint $table) => $table->dropIndex(['users_id']));
        Schema::table('place_reviews', fn (Blueprint $table) => $table->dropIndex(['places_id']));
    }
};
