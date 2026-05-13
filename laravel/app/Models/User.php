<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\Pivot;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use App\Models\Venue;
use App\Models\Offer;
use App\Models\Payment;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * @property int $id
 * @property string $name
 * @property string $email
 * @property \Illuminate\Support\Carbon|null $email_verified_at
 * @property string $password
 * @property string|null $remember_token
 * @property \Illuminate\Support\Carbon|null $created_at
 * @property \Illuminate\Support\Carbon|null $updated_at
 * @property-read \Illuminate\Notifications\DatabaseNotificationCollection<int, \Illuminate\Notifications\DatabaseNotification> $notifications
 * @property-read int|null $notifications_count
 * @method static \Database\Factories\UserFactory factory($count = null, $state = [])
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User newModelQuery()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User newQuery()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User query()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User whereCreatedAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User whereEmail($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User whereEmailVerifiedAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User whereId($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User whereName($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User wherePassword($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User whereRememberToken($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User whereUpdatedAt($value)
 * @property \Illuminate\Support\Carbon|null $premium_until
 * @property-read \Illuminate\Database\Eloquent\Collection<int, \App\Models\Event> $favouriteEvents
 * @property-read int|null $favourite_events_count
 * @property-read \Illuminate\Database\Eloquent\Collection<int, Venue> $favouriteVenue
 * @property-read int|null $favourite_venue_count
 * @property-read bool $has_premium
 * @property-read float $premium_price
 * @property-read \Illuminate\Database\Eloquent\Collection<int, Payment> $payments
 * @property-read int|null $payments_count
 * @property-read \Illuminate\Database\Eloquent\Collection<int, \Laravel\Sanctum\PersonalAccessToken> $tokens
 * @property-read int|null $tokens_count
 * @property-read \Illuminate\Database\Eloquent\Collection<int, Offer> $usedOffers
 * @property-read int|null $used_offers_count
 * @method static \Illuminate\Database\Eloquent\Builder<static>|User wherePremiumUntil($value)
 * @mixin \Eloquent
 */
class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasFactory, Notifiable, HasApiTokens;

    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'premium_until'
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'premium_until' => 'datetime',
    ];

    /**
     * The accessors to append to the model's array form.
     *
     * @var list<string>
     */
    protected $appends = [
        'has_premium', 
        'premium_price'
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }
    /**
     * Checks if user has premium
     * @return bool
     */
    public function getHasPremiumAttribute(): bool
    {
        $currentExpiry = $this->premium_until;
        if ($currentExpiry && $currentExpiry->isFuture()) {
            return true;
        }
        return false;
    }

    /**
     * Returns price of premium for user.
     * @return float
     */
    public function getPremiumPriceAttribute(): float
    {
        return 75.00;
    }

    /**
     * Offers for the venue.
     * @return HasMany
     */
    public function payments() : HasMany
    {
        return $this->hasMany(Payment::class);
    }

    /**
     * Starts or extends existing premium by provided days
     * @param mixed $days
     * @return bool
     */
    public function extendPremium($days = 30) : bool
    {
        $currentExpiry = $this->premium_until;
        
        // If they have an active sub that ends in the future, start from there.
        // Otherwise, start from right now.
        $startDate = ($currentExpiry && $currentExpiry->isFuture()) 
            ? $currentExpiry 
            : now();

        $this->premium_until = $startDate->copy()->addDays($days);
        return $this->save();
    }

    /**
     * List of users favourite venues
     * @return BelongsToMany<Venue, User, Pivot>
     */
    public function favouriteVenue(): BelongsToMany
    {
        return $this->belongsToMany(Venue::class, "favourite_venues");
    }

    /**
     * List of users favourite events
     * @return BelongsToMany<Event, User, Pivot>
     */
    public function favouriteEvents(): BelongsToMany
    {
        return $this->belongsToMany(Event::class, "favourite_events");
    }

    /**
     * List of already used offers
     * @return BelongsToMany<Offer, User, Pivot>
     */
    public function usedOffers(): BelongsToMany
    {
        return $this->belongsToMany(Offer::class, "used_offers")->withPivot("used_at");
    }

    /**
     * Method for using offer
     * @param Offer $offer
     * @return \Carbon\CarbonInterface
     */
    public function useOffer(Offer $offer): Carbon
    {
        $used_at = now();
        $this->usedOffers()->attach($offer->id, ['used_at' => $used_at]);
        return $used_at;
    }
}
