<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TestController extends Controller
{
    /**
     * Method for testing: unuse all offers for every user
     *
     * @return \Illuminate\Http\JsonResponse
     */
    public function unuseAllOffers(Request $request)
    {
        DB::table('used_offers')->truncate();

        return response()->json([
            'message' => 'System-wide offer reset complete.',
        ]);
    }

    /**
     * Method for testing: reset premium for all users
     *
     * @return \Illuminate\Http\JsonResponse
     */
    public function resetAllPremiums(Request $request)
    {
        DB::table('users')->update([
            'premium_until' => null,
        ]);

        return response()->json([
            'message' => 'System-wide premium reset complete.',
        ]);
    }
}
