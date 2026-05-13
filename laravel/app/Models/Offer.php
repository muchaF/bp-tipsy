<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\Venue;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Relations\Pivot;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

/**
 * @property int $id
 * @property \Illuminate\Support\Carbon|null $created_at
 * @property \Illuminate\Support\Carbon|null $updated_at
 * @property int $venue_id
 * @property string $description
 * @property \Illuminate\Support\Carbon $valid_from
 * @property \Illuminate\Support\Carbon $valid_until
 * @property-read Venue $venue
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer newModelQuery()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer newQuery()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer query()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereCreatedAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereDescription($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereId($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereUpdatedAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereValidFrom($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereValidUntil($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereVenueId($value)
 * @property string $name
 * @property bool $premium_only
 * @property-read bool $is_active
 * @property-read bool $is_usable
 * @property-read \Carbon\Carbon|null $used_at
 * @property-read \Illuminate\Database\Eloquent\Collection<int, \App\Models\User> $usedBy
 * @property-read int|null $used_by_count
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer active()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer upcoming()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer whereName($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|Offer wherePremiumOnly($value)
 * @mixin \Eloquent
 */
class Offer extends Model
{
    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'venue_id',
        'description',
        'valid_from',
        'valid_until',
        'premium_only'
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'valid_from' => 'datetime',
        'valid_until' => 'datetime',
        'used_at' => 'datetime',
        'premium_only' => 'bool'
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'created_at', 
        'updated_at', 
    ];

    /**
     * The accessors to append to the model's array form.
     *
     * @var list<string>
     */
    protected $appends = [
        'is_active', 
        'is_usable', 
        'used_at'
    ];

    /**
     * Venue which offer belongs to.
     * @return BelongsTo<Venue, Offer>
     */
    public function venue(): BelongsTo
    {
        return $this->BelongsTo(Venue::class);
    }

    /**
     * Scope a query to include only currently valid offers
     * @param mixed $query
     */
    public function scopeActive($query) 
    {
        $current_time = now();
        return $query->where('valid_from',  '<=', $current_time)
                     ->where('valid_until', '>=', $current_time);
    }

    /**
     * Scope a query to include only upcomming offers
     * @param mixed $query
     */
    public function scopeUpcoming($query) 
    {
        $current_time = now();
        return $query->where('valid_until', '>=', $current_time);
    }


    /**
     * Checks if offer is currently active
     * @return bool
     */
    public function getIsActiveAttribute(): bool
    {
        $now = now();
        return $this->valid_from <= $now && $this->valid_until >= $now;
    }

    /**
     * Check if is usable for user using sanctum
     * @return bool
     */
    public function getIsUsableAttribute(): bool
    {
        $user = auth("sanctum")->user();
        if (!$user) {
            return false;
        }
        if ( $user->has_premium || !$this->premium_only ) {
            return true;
        }
        return false;
    }

    /**
     * List of users who already used this offer
     * @return BelongsToMany<User, Offer, Pivot>
     */
    public function usedBy(): BelongsToMany 
    {
        return $this->belongsToMany(User::class, 'used_offers')
        ->withPivot('used_at') 
        ->withTimestamps();    
    }

    /**
     * Returns timestamp when user used this offer, 
     * or null if he did not or is not verified using santum 
     * @return Carbon|null
     */
    public function getUsedAtAttribute(): ?Carbon
    {
        $user = auth("sanctum")->user();
        if (!$user) {
            return null;
        }
        $used = $this->usedBy()->where('user_id', $user->id)->first();

        if ($used == null) {
            return null;
        }

        return Carbon::parse($used->pivot->used_at);  
    }
}
