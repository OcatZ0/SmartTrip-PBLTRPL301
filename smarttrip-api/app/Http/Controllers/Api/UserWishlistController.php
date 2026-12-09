<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PlaceResource;
use App\Models\Place;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Knuckles\Scribe\Attributes\Endpoint;
use Knuckles\Scribe\Attributes\Group;

/**
 * F007 revisi 2026-10-13: wishlist pribadi user (tombol hati di katalog B1,
 * tab Wishlist B3), terpisah dari wishlist per trip (WishlistController)
 * yang dipakai generate. Tidak ada paginasi: satu user wajarnya cuma
 * menyimpan puluhan tempat.
 */
#[Group('Wishlist Pribadi', 'Tempat yang disimpan pengguna, terpisah dari trip.')]
class UserWishlistController extends Controller
{
    #[Endpoint('Lihat wishlist pribadi', 'Terbaru di atas.')]
    public function index(Request $request)
    {
        $places = $request->user()->wishlistPlaces()
            ->withAvg('reviews', 'rating')
            ->withCount('reviews')
            ->with('categories')
            ->orderByPivot('added_at', 'desc')
            ->get();

        return PlaceResource::collection($places);
    }

    #[Endpoint('Simpan tempat', 'Menyimpan tempat yang sama dua kali tidak dianggap error.')]
    public function store(Request $request)
    {
        $data = $request->validate([
            'places_id' => ['required', 'integer', Rule::exists('places', 'places_id')->whereNull('deleted_at')],
        ]);

        // Menyimpan tempat yang sama dua kali = no-op, bukan error.
        try {
            $added = $request->user()->wishlistPlaces()->syncWithoutDetaching([$data['places_id']])['attached'] !== [];
        } catch (UniqueConstraintViolationException) {
            // A double tap: the other request saved it first.
            $added = false;
        }

        return response()->json(
            ['message' => $added ? __('Tempat disimpan ke wishlist.') : __('Tempat sudah ada di wishlist.')],
            $added ? 201 : 200
        );
    }

    #[Endpoint('Hapus tempat', 'Menghapus tempat dari wishlist pribadi.')]
    public function destroy(Request $request, Place $place)
    {
        $request->user()->wishlistPlaces()->detach($place->places_id);

        return response()->json(['message' => __('Tempat dihapus dari wishlist.')]);
    }
}
