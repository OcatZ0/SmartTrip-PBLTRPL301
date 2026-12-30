<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (! $this->hasActorRoles()) {
            return;
        }

        // role is left out, so the app role cannot create an admin.
        DB::statement('REVOKE INSERT ON users FROM wisatawan');
        DB::statement('GRANT INSERT (name, email, password, email_verified_at, google_id) ON users TO wisatawan');

        // An admin resets the password at /admin/reset-password, which also logs their phones out.
        DB::statement('GRANT UPDATE (password) ON users TO admin');
        DB::statement('GRANT SELECT (tokenable_type, tokenable_id), DELETE ON personal_access_tokens TO admin');

        DB::unprepared(<<<'SQL'
            CREATE FUNCTION refuse_password_write() RETURNS trigger LANGUAGE plpgsql AS $$
            BEGIN
                RAISE EXCEPTION 'role % may not change this password', current_user USING ERRCODE = 'insufficient_privilege';
            END $$;

            CREATE TRIGGER users_password_by_role BEFORE UPDATE OF password ON users FOR EACH ROW
                WHEN ((current_user = 'wisatawan' AND OLD.role = 'admin') OR (current_user = 'admin' AND OLD.role <> 'admin'))
                EXECUTE FUNCTION refuse_password_write();
            SQL);

        // Without this the app role could write its own reset token for an admin and use the real form.
        // public.users, because a temporary table named users would otherwise be read instead.
        DB::unprepared(<<<'SQL'
            CREATE FUNCTION refuse_admin_reset_token() RETURNS trigger LANGUAGE plpgsql AS $$
            BEGIN
                IF current_user = 'wisatawan' AND EXISTS (SELECT 1 FROM public.users WHERE email = NEW.email AND role = 'admin') THEN
                    RAISE EXCEPTION 'role % may not write a reset token for an admin', current_user USING ERRCODE = 'insufficient_privilege';
                END IF;
                RETURN NEW;
            END $$;

            CREATE TRIGGER password_reset_tokens_not_for_admins BEFORE INSERT OR UPDATE ON password_reset_tokens
                FOR EACH ROW EXECUTE FUNCTION refuse_admin_reset_token();
            SQL);
    }

    public function down(): void
    {
        if (! $this->hasActorRoles()) {
            return;
        }

        DB::unprepared(<<<'SQL'
            DROP TRIGGER password_reset_tokens_not_for_admins ON password_reset_tokens;
            DROP FUNCTION refuse_admin_reset_token();
            DROP TRIGGER users_password_by_role ON users;
            DROP FUNCTION refuse_password_write();
            REVOKE SELECT (tokenable_type, tokenable_id), DELETE ON personal_access_tokens FROM admin;
            REVOKE UPDATE (password) ON users FROM admin;
            GRANT INSERT ON users TO wisatawan;
            SQL);
    }

    private function hasActorRoles(): bool
    {
        return DB::getDriverName() === 'pgsql'
            && DB::table('pg_roles')->whereIn('rolname', ['admin', 'wisatawan'])->count() === 2;
    }
};
