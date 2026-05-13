<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;
use Illuminate\Validation\Rule;
use Illuminate\Http\JsonResponse;
use App\Models\User;


class AuthController extends Controller
{
    /**
     * Validates credentials if they match any registered user
     * Returns Bearer authorization token if match is found
     * @param Request $request
     * @return JsonResponse
     */
    public function login(Request $request)
    {
        $request->validate([
            'email'       => 'required|email',
            'password'    => 'required',
            'device_name' => 'required'
        ], [
            'email.required'       => 'Email je povinný.',
            'email.email'          => 'Zadejte platnou emailovou adresu.',
            'password.required'    => 'Heslo je povinné.',
            'device_name.required' => "Jmeno zařízení je povinné"
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'message' => 'Zadané údaje jsou nesprávné.' 
            ], 422);
        }

        $user->tokens()->delete();

        $token = $user->createToken($request->device_name)->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type'   => 'Bearer',
            'user'         => $user,
            'message'      => 'Přihlášení proběhlo úspěšně.'
        ], 200);
    }

    /**
     * Creates new user account if email is not already used and password matches requirments
     * @param Request $request
     * @return JsonResponse
     */
    public function registration(Request $request)
    {
        $request->validate([
            'email' => ['required','email', Rule::unique('users')],
            'password' => ['required', Password::min(6)],
            'device_name' => 'required'

        ], [
            'email.required' => 'Email je povinný.',
            'email.email' => 'Zadejte platnou emailovou adresu.',
            'email.unique' => 'Tento email již někdo používá.',
            'password.required' => 'Heslo je povinné.',
            'password.min' => 'Heslo musí mít alespoň 6 znaků.',
            'device_name.required' => "Jmeno zařízení je povinné"
        ]);


        $user = User::create([
            'name' => 'name',
            'email'    => $request->email,
            'password' => Hash::make($request->password),
        ]);

        $token = $user->createToken($request->device_name)->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type'   => 'Bearer',
            'user'         => $user,
            'message'      => 'Registrace proběhla úspěšně.'
        ], 201);
    }

    /**
     * Reset password and sends it to the provided email address
     * @param Request $request
     * @return JsonResponse
     */
    public function resetPassword(Request $request)
    {
        $request->validate([
            'email' => ['required'],
        ], [
            'email.required' => 'Email je povinný.',
        ]);

        return response()->json([
            'message'      => 'Nové přístupové údaje budou zaslány na emailovou adresu'
        ], 201);
    }

    /**
     * Verify if token is still valid
     * @param Request $request
     * @return JsonResponse
     */
    public function status(Request $request)
    {
        if(auth('sanctum')->check()) {
            $user = auth('sanctum')->user();

            return response()->json($user);
        }

        return response()->json([
            'message' => 'Invalid or expired token.'
        ], 401);
    }
}