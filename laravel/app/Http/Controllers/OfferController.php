<?php

namespace App\Http\Controllers;

use App\Models\Offer;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OfferController extends Controller
{
    /**
     * Validation and activation/usage of specific offer for the authenticated user
     *
     * @return JsonResponse
     */
    public function use(Request $request)
    {
        $request->validate([
            'offer_id' => 'required|exists:offers,id',
        ]);

        $offer = Offer::find($request->offer_id);
        $user = $request->user();

        if (! $offer->is_active) {
            return response()->json(['message' => 'This offer is no longer active.'], 420);
        }

        if ($user->usedOffers()->where('offer_id', $offer->id)->exists()) {
            return response()->json(['message' => 'This offer is already used.'], 421);
        }

        if (!$user->has_premium && $offer->premium_only) {
            return response()->json(['message' => 'Only premium members can use this offer'], 422);
        }

        $used_at = $user->useOffer($offer);

        return response()->json([
            'message' => 'Offer Activated',
            'used_at' => $used_at,
        ], 201);
    }
}
