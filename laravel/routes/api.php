<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\EventController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\VenueController;
use App\Http\Controllers\OfferController;
use App\Http\Controllers\PaymentController;
use App\Http\Controllers\TestController;
use App\Http\Controllers\UserController;


/**
 * Authentization
 */
Route::post('/login', [AuthController::class, 'login']);
Route::post('/registration', [AuthController::class, 'registration']);
Route::get('/auth/status', [AuthController::class, 'status']);
Route::post('/reset_password', [AuthController::class, 'resetPassword']);

/**
 * Venues 
 */
Route::get('/venues/in_area', [VenueController::class, 'inArea']);
Route::get('/venues/in_area_count', [VenueController::class, 'inAreaCount']);
Route::get('/venues/{venue}', [VenueController::class, 'show']);
Route::middleware('auth:sanctum')->post('/venues/toggle_favourite', [VenueController::class, 'toggleFavourite']);

/**
 * Events
 */
Route::get('/events', [EventController::class, 'index']);
Route::middleware('auth:sanctum')->post('/events/toggle_favourite', [EventController::class, 'toggleFavourite']);

/**
 * Offers
 */
Route::middleware('auth:sanctum')->post('/offer/use', [OfferController::class, 'use']);

/**
 * Payments
 */
Route::get('/payment/config', [PaymentController::class, 'index']);
Route::middleware('auth:sanctum')->post('/payment/validate', [PaymentController::class, 'validate']);

/**
 * Account managment
 */
Route::middleware('auth:sanctum')->get('/user/favourite_venues', [UserController::class, 'favouriteVenues']);
Route::middleware('auth:sanctum')->post('/user/change_email', [UserController::class, 'updateEmail']);
Route::middleware('auth:sanctum')->post('/user/change_password', [UserController::class, 'updatePassword']);

/**
 * Routes for testing
 */
// Route::post('/unuseAllOffers', [TestController::class, 'unuseAllOffers']);
// Route::post('/resetAllPremiums', [TestController::class, 'resetAllPremiums']);

