<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use App\Models\Event;
use Illuminate\Http\JsonResponse;

use App\Models\User;
use App\Models\Venue;


class EventController extends Controller
{
    /**
     * List active or upcomming events ordered by starting date
     * @param Request $request
     * @return JsonResponse
     */
    public function index(Request $request)
    {
        $events = Event::relevant()->orderBy("starts_at")->get();
        return response()->json([
            'events' => $events
        ]);
    }

    /**
     * Add or removes event as favourite for the user
     * @param Request $request
     * @return JsonResponse
     */
    public function toggleFavourite(Request $request) {
        $request->validate([
            'event_id' => 'required|exists:events,id'
        ]);
        $event_id = $request->event_id;
        $user = $request->user();
        $event = Event::find($event_id);

        $toggle_result = $user->favouriteEvents()->toggle($event_id);
        $added_to_favourite = count($toggle_result['attached']) > 0;

        $new_favourite_cout = $event->favouriteBy->count();

        return response()->json([
            'message' => 'Action success',
            'added_to_favourite' => $added_to_favourite,
            'new_favourite_count' => $new_favourite_cout
        ]);
    }
}