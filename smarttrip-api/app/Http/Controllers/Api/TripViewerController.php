<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\TripInviteMail;
use App\Models\Trip;
use App\Models\User;
use App\Services\EmailJs;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Knuckles\Scribe\Attributes\Endpoint;
use Knuckles\Scribe\Attributes\Group;

/**
 * F015+F016 (docs/prd design spec Section 9 & 12) - Trip Viewer.
 * F015 (sisi pemilik): kirim link undangan lewat email, list/cabut viewer, generate/
 * matikan link undangan (viewer_invite_token). F016 (sisi penerima):
 * klaim akses lewat link (join()) - daftar "Dibagikan ke Saya"
 * (GET /api/trips/shared) ada di TripController::shared().
 */
#[Group('Berbagi Trip', 'Undang viewer lewat email atau link. Viewer hanya bisa melihat, tidak bisa mengubah.')]
class TripViewerController extends Controller
{
    #[Endpoint('Daftar viewer', 'Hanya pemilik trip.')]
    public function index(Request $request, Trip $trip)
    {
        if (! $trip->isOwnedBy($request->user())) {
            abort(403);
        }

        $viewers = $trip->viewers()->select('users.users_id', 'name', 'email')->get();

        return response()->json([
            'data' => $viewers->map(fn ($viewer) => [
                'users_id' => $viewer->users_id,
                'name' => $viewer->name,
                'email' => $viewer->email,
                'added_at' => $viewer->pivot->added_at,
            ])->values(),
        ]);
    }

    /**
     * Only emails the trip's invite link: the invitee becomes a viewer when
     * they open it and join (join()), so nobody is added to a trip without
     * their own action. The answer is the same whether the email belongs to
     * an account or not, so it cannot be used to find out who has one, and
     * only an account that is not a viewer yet gets the email.
     */
    #[Endpoint('Undang viewer lewat email', 'Mengirim link undangan ke email; penerima menjadi viewer setelah membuka link.')]
    public function store(Request $request, Trip $trip)
    {
        $owner = $request->user();
        if (! $trip->isOwnedBy($owner)) {
            abort(403);
        }

        User::normalizeRequestEmail($request);
        $data = $request->validate([
            'email' => ['required', 'email'],
        ]);

        if ($data['email'] === $owner->email) {
            return response()->json([
                'message' => __('Tidak bisa mengundang diri sendiri sebagai viewer.'),
                'errors' => ['email' => [__('Tidak bisa mengundang diri sendiri sebagai viewer.')]],
            ], 422);
        }

        $token = $this->inviteToken($trip);
        $invitee = User::whereNull('deleted_at')->where('email', $data['email'])->first();

        if ($invitee && ! $trip->viewers()->where('users.users_id', $invitee->users_id)->exists()) {
            $this->sendInviteEmail($trip, $owner, $invitee, route('trip.invite', $token));
        }

        return response()->json([
            'message' => __('Undangan dikirim jika email tersebut terdaftar di SmartTrip.'),
            'viewer_invite_token' => $token,
        ], 202);
    }

    #[Endpoint('Cabut akses viewer', 'Hanya pemilik trip.')]
    public function destroy(Request $request, Trip $trip, int $viewer)
    {
        if (! $trip->isOwnedBy($request->user())) {
            abort(403);
        }

        if (! $trip->viewers()->where('users.users_id', $viewer)->exists()) {
            abort(404);
        }

        $trip->viewers()->detach($viewer);

        return response()->json(['message' => __('Akses viewer dicabut.')]);
    }

    /**
     * Idempotent (Section 10) - link yang sama terus
     * dipakai sampai sengaja di-reset, bukan generate ulang tiap tap.
     */
    #[Endpoint('Buat link undangan', 'Link yang sama dipakai terus sampai dimatikan.')]
    public function storeInviteLink(Request $request, Trip $trip)
    {
        if (! $trip->isOwnedBy($request->user())) {
            abort(403);
        }

        return response()->json(['viewer_invite_token' => $this->inviteToken($trip)]);
    }

    /**
     * Cuma menutup jalur masuk baru - viewer yang sudah join lewat link
     * lama tetap punya akses, baris trip_viewers-nya tidak disentuh.
     */
    #[Endpoint('Matikan link undangan', 'Viewer yang sudah bergabung tetap punya akses.')]
    public function destroyInviteLink(Request $request, Trip $trip)
    {
        if (! $trip->isOwnedBy($request->user())) {
            abort(403);
        }

        $trip->update(['viewer_invite_token' => null]);

        return response()->json(['message' => __('Link undangan dimatikan.')]);
    }

    /**
     * F016 - klaim akses viewer lewat link. Butuh login (beda dari Section
     * 10 yang anon) - route ini sudah di dalam grup auth:sanctum. Tidak ada
     * langkah accept/reject terpisah, begitu berhasil auth langsung masuk.
     */
    #[Endpoint('Gabung lewat link', 'Menjadi viewer trip dari token di link undangan.')]
    public function join(Request $request, string $viewerInviteToken)
    {
        $trip = Trip::where('viewer_invite_token', $viewerInviteToken)->first();

        if (! $trip) {
            abort(404);
        }

        $user = $request->user();

        if (! $trip->isOwnedBy($user)) {
            $this->addViewer($trip, $user->users_id);
        }

        // The app only needs the id; it opens the trip detail next.
        return response()->json(['trips_id' => $trip->trips_id]);
    }

    private function addViewer(Trip $trip, int $usersId): void
    {
        if ($trip->viewers()->where('users.users_id', $usersId)->exists()) {
            return;
        }

        try {
            $trip->viewers()->attach($usersId, ['added_at' => now()]);
        } catch (UniqueConstraintViolationException) {
            // A double tap: the other request added it first.
        }
    }

    private function inviteToken(Trip $trip): string
    {
        if ($trip->viewer_invite_token === null) {
            // 40 random characters never collide in practice; the unique index
            // still guards the column.
            $trip->update(['viewer_invite_token' => Str::random(40)]);
        }

        return $trip->viewer_invite_token;
    }

    /** A failed send is logged by EmailJs; the owner can still share the link. */
    private function sendInviteEmail(Trip $trip, User $owner, User $invitee, string $inviteUrl): void
    {
        $subject = "{$owner->name} mengundangmu ke trip SmartTrip";

        EmailJs::deliver($invitee->email, new TripInviteMail($subject, $owner->name, $trip->title, $inviteUrl), [
            'subject' => $subject,
            'heading' => 'Kamu diundang melihat trip',
            'message' => "Halo {$invitee->name}, {$owner->name} mengundangmu melihat trip \"{$trip->title}\" di SmartTrip Batam. Tekan tombol di bawah ini untuk bergabung sebagai viewer.",
            'action_label' => 'Lihat Trip',
            'action_url' => $inviteUrl,
            'note' => 'Kamu baru bisa melihat trip ini setelah membuka tautan di atas, dan hanya bisa melihat, tidak mengubahnya. Abaikan email ini jika kamu tidak mengenal pengirimnya.',
        ]);
    }
}
