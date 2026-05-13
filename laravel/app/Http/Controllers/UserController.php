<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;
use Illuminate\Http\JsonResponse;

/**
 * @OA\Info(title="My API", version="1.0")
 */
class UserController extends Controller
{
    /**
     * Retrives list of users favourite venues
     * @param Request $request
     * @return JsonResponse
     */
    public function favouriteVenues(Request $request)
    {
        $user = auth('sanctum')->user();
        $venues = $user->favouriteVenue()->with(['openingHours'])->with(['offers' => function ($query) {$query->upcoming()->limit(1);}])->get();

        return response()->json([
            "server_time" => now(),
            "venues" => $venues
        ]);
    }

    /**
     * Change email to new one if provided predentials are correct
     * @param Request $request
     * @return JsonResponse
     */
    public function updateEmail(Request $request)
    {
        $user = auth('sanctum')->user();

        $request->validate([
            'email' => [
                'required',
                'email',
                Rule::unique('users')->ignore($user->id), 
            ],
            'password' => ['required', 'current_password'],
        ], [
            'email.required' => 'Email je povinný.',
            'email.email' => 'Zadejte platnou emailovou adresu.',
            'email.unique' => 'Tento email již někdo používá.',
            'password.required' => 'Pro potvrzení změn musíte zadat heslo.',
            'password.current_password' => 'Zadané heslo není správné.',
        ]);

        $user->fill([
            'email' => $request->email,
            'email_verified_at' => null,
        ]);

        $user->save();

        return response()->json([
            'message' => 'Email byl úspěšně změněn.'
        ], 200);
    }

    /**
     * Change password to new one if provided predentials are correct
     * @param Request $request
     * @return JsonResponse
     */
    public function updatePassword(Request $request)
{
    $user = auth('sanctum')->user();

    $request->validate([
        'password' => ['required', 'current_password'],
        'new_password' => [
            'required', 
            Password::min(6)
        ],
    ], [
        'password.required' => 'Současné heslo je povinné.',
        'password.current_password' => 'Zadané současné heslo není správné.',
        'new_password.required' => 'Nové heslo je povinné.',
        'new_password.min' => 'Nové heslo musí mít alespoň 6 znaků.',
    ]);

    $user->update([
        'password' => Hash::make($request->new_password),
    ]);

    return response()->json([
        'message' => 'Heslo bylo úspěšně změněno.'
    ], 200);
}
}