<?php

namespace App\Http\Controllers;

use App\Models\AreaCount;
use App\Models\Venue;
use Illuminate\Http\Request;
use \Illuminate\Http\JsonResponse;


class VenueController extends Controller
{
    /**
     * Retrieves all venues within boundaries with theri cupons and favourite status
     * Includes current opening hours and server time for syncing
     * 
     * @param Request $request
     * @return JsonResponse
     */
    public function inArea(Request $request)
    {
        $request->validate([
            'north' => 'required|numeric',
            'east' => 'required|numeric',
            'south' => 'required|numeric',
            'west' => 'required|numeric',
        ]);

        $venues = Venue::with(['openingHours'])->with(['offers' => function ($query) {
            $query->upcoming()->limit(1);
        }])
            ->inBounds($request->north, $request->east, $request->south, $request->west)
            ->get();

        return response()->json([
            'server_time' => now(),
            'venues' => $venues,
        ]);
    }

    /**
     * Retrieves count of venue for every map area within boundaries.
     * Used instead of inArea when showing large area on the map.
     * @param Request $request
     * @return JsonResponse
     */
    public function inAreaCount(Request $request)
    {
        $request->validate([
            'north' => 'required|numeric',
            'east' => 'required|numeric',
            'south' => 'required|numeric',
            'west' => 'required|numeric',
            'zoom_level' => 'required|numeric',
        ]);

        $areaCount = AreaCount::inBounds($request->north, $request->east, $request->south, $request->west)->where('zoom_level', $request->zoom_level)->get();

        return response()->json([
            'area_counts' => $areaCount,
        ]);
    }

    /**
     * Get full detail about specific venue
     * @param string $id
     * @return JsonResponse
     */
    public function show(string $id)
    {
        $venue = Venue::with(['openingHours', 'offers' => function ($query) {
            $query->upcoming()->limit(1);
        }])->findOrFail($id);

        return response()->json([
            'server_time' => now(),
            'venue' => $venue,
        ]);
    }

    /**
     * Add or removes venue as favourite for the user
     * @param Request $request
     * @return JsonResponse
     */
    public function toggleFavourite(Request $request)
    {
        $request->validate([
            'venue_id' => 'required|exists:venues,id',
        ]);
        $venue_id = $request->venue_id;

        $user = $request->user();

        $toggle_result = $user->favouriteVenue()->toggle($venue_id);

        $added_to_favourite = count($toggle_result['attached']) > 0;

        return response()->json([
            'message' => 'Action success',
            'added_to_favourite' => $added_to_favourite,
        ]);
    }
}
