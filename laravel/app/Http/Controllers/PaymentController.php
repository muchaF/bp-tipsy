<?php

namespace App\Http\Controllers;

use Exception;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PaymentController extends Controller
{
    /**
     * Returns billing informations for in app premium purcheses for the user.
     *
     * @return JsonResponse
     */
    public function index(Request $request)
    {
        $price = 75;
        if (auth('sanctum')->check()) {
            $price = auth('sanctum')->user()->premium_price;
        }

        // Config from https://github.com/google-pay/flutter-plugin/blob/main/pay/example/lib/payment_configurations.dart
        return response()->json([
            'apple' => '
            {
                "provider": "apple_pay",
                "data": {
                    "merchantIdentifier": "merchant.com.example.test",
                    "displayName": "Example Merchant Name",
                    "merchantCapabilities": ["3DS", "debit", "credit"],
                    "supportedNetworks": ["visa", "masterCard"],
                    "countryCode": "CZ",
                    "currencyCode": "CZK"
                }
            }
            ',
            'google' => '
            {
                "provider": "google_pay",
                "data": {
                    "environment": "TEST",
                    "apiVersion": 2,
                    "apiVersionMinor": 0,
                    "allowedPaymentMethods": [
                    {
                        "type": "CARD",
                        "tokenizationSpecification": {
                        "type": "PAYMENT_GATEWAY",
                        "parameters": {
                            "gateway": "example",
                            "gatewayMerchantId": "exampleGatewayMerchantId"
                        }
                        },
                        "parameters": {
                        "allowedCardNetworks": ["VISA", "MASTERCARD"],
                        "allowedAuthMethods": ["PAN_ONLY", "CRYPTOGRAM_3DS"],
                        "billingAddressRequired": true,
                        "billingAddressParameters": {
                            "format": "FULL",
                            "phoneNumberRequired": true
                        }
                        }
                    }
                    ],
                    "merchantInfo": {
                    "merchantName": "Example Merchant Name"
                    },
                    "transactionInfo": {
                    "countryCode": "CZ",
                    "currencyCode": "CZK"
                    }
                }
            }
            ',
            'payment_item' => [
                'label' => 'Premium na 30 dní',
                'amount' => $price,
            ],
        ], 200);
    }

    /**
     * Validate incoming payment data and activates/extends premium for the user.
     *
     * @return JsonResponse
     */
    public function validate(Request $request)
    {
        $request->validate([
            'payment_result' => 'required',
        ]);

        $user = auth('sanctum')->user();
        $price = $user->premium_price;

        // Whole payment results
        $paymentResult = $request->input('payment_result');
        $token = $result['paymentMethodData']['tokenizationData']['token'] ?? uniqid('test_');

        try {
            DB::transaction(function () use ($user, $price, $token, $paymentResult) {
                $user->payments()->create([
                    'amount' => $price,
                    'currency' => 'CZK',
                    'payment_data' => $paymentResult,
                    'transaction_id' => $token,
                    'received_at' => now(),
                ]);

                $user->extendPremium();
            });
        } catch (Exception $e) {
            return response()->json([
                'error' => $e->getMessage(),
                'message' => 'Payment failed',
            ], 500);
        }

        $user->refresh();

        return response()->json([
            'message' => 'Premium extended',
            'has_premium' => $user->has_premium,
            'premium_until' => $user->premium_until ? $user->premium_until : null,
        ], 201);
    }
}
