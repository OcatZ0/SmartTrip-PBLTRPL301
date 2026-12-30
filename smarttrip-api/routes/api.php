<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\ItineraryItemController;
use App\Http\Controllers\Api\PlaceController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\ReviewController;
use App\Http\Controllers\Api\TripController;
use App\Http\Controllers\Api\TripViewerController;
use App\Http\Controllers\Api\UserWishlistController;
use App\Http\Controllers\Api\WishlistController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Knuckles\Scribe\Attributes\Endpoint;
use Knuckles\Scribe\Attributes\Group;

Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/places', [PlaceController::class, 'index']);
Route::get('/places/kecamatan', [PlaceController::class, 'kecamatan']);
Route::get('/places/{place}', [PlaceController::class, 'show']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/profile/preferences', [ProfileController::class, 'show']);
    Route::put('/profile/preferences', [ProfileController::class, 'update']);

    Route::get('/wishlist', [UserWishlistController::class, 'index']);
    Route::post('/wishlist', [UserWishlistController::class, 'store']);
    // withTrashed: a place the admin deleted can still be removed from a wishlist.
    Route::delete('/wishlist/{place}', [UserWishlistController::class, 'destroy'])->withTrashed();

    Route::get('/trips', [TripController::class, 'index']);
    Route::post('/trips', [TripController::class, 'store']);
    Route::get('/trips/shared', [TripController::class, 'shared']);
    Route::post('/trips/join-viewer/{viewerInviteToken}', [TripViewerController::class, 'join']);
    Route::get('/trips/{trip}', [TripController::class, 'show']);
    Route::delete('/trips/{trip}', [TripController::class, 'destroy']);
    Route::patch('/trips/{trip}', [TripController::class, 'update']);
    Route::post('/trips/{trip}/weights', [TripController::class, 'weights']);
    Route::post('/trips/{trip}/hotel', [TripController::class, 'hotel'])->middleware('throttle:routes');
    Route::put('/trips/{trip}/days/{dayNumber}/points', [TripController::class, 'dayPoints'])->whereNumber('dayNumber')->middleware('throttle:routes');
    Route::get('/trips/{trip}/hotel-options', [TripController::class, 'hotelOptions']);
    Route::post('/trips/{trip}/generate', [TripController::class, 'generate'])->middleware('throttle:routes');

    Route::get('/trips/{trip}/viewers', [TripViewerController::class, 'index']);
    Route::post('/trips/{trip}/viewers', [TripViewerController::class, 'store'])->middleware('throttle:invite-email');
    Route::delete('/trips/{trip}/viewers/{viewer}', [TripViewerController::class, 'destroy']);
    Route::post('/trips/{trip}/viewer-invite-link', [TripViewerController::class, 'storeInviteLink']);
    Route::delete('/trips/{trip}/viewer-invite-link', [TripViewerController::class, 'destroyInviteLink']);

    Route::get('/trips/{trip}/wishlist', [WishlistController::class, 'index']);
    Route::post('/trips/{trip}/wishlist', [WishlistController::class, 'store']);
    Route::delete('/trips/{trip}/wishlist/{wishlist}', [WishlistController::class, 'destroy']);

    Route::get('/itinerary-items/{itineraryItem}/swap-candidates', [ItineraryItemController::class, 'swapCandidates']);
    Route::patch('/itinerary-items/{itineraryItem}', [ItineraryItemController::class, 'update'])->middleware('throttle:routes');
    Route::post('/itinerary-items/{itineraryItem}/visit', [ItineraryItemController::class, 'visit']);

    Route::post('/places/{place}/reviews', [ReviewController::class, 'store']);
    Route::patch('/reviews/{review}', [ReviewController::class, 'update']);
    Route::delete('/reviews/{review}', [ReviewController::class, 'destroy']);
});

Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:auth-email');
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:login');
    Route::post('/google', [AuthController::class, 'loginWithGoogle'])->middleware('throttle:google-login');
    Route::post('/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:auth-email');
    Route::post('/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');
    Route::put('/password', [AuthController::class, 'changePassword'])->middleware('auth:sanctum');
});

Route::get('/user', #[Group('Profil')] #[Endpoint('Data akun login', 'Nama, email, peran, dan status kata sandi akun pemilik token.')] function (Request $request) {
    return $request->user()->withAccountFlags();
})->middleware('auth:sanctum');
