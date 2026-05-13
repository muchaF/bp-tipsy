<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id
 * @property \Illuminate\Support\Carbon|null $created_at
 * @property \Illuminate\Support\Carbon|null $updated_at
 * @property int $venue_id
 * @property int $day_of_week
 * @property string|null $opens_at
 * @property string|null $closes_at
 * @property int $is_closed
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour newModelQuery()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour newQuery()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour query()
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereClosesAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereCreatedAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereDayOfWeek($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereId($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereIsClosed($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereOpensAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereUpdatedAt($value)
 * @method static \Illuminate\Database\Eloquent\Builder<static>|OpeningHour whereVenueId($value)
 * @mixin \Eloquent
 */
class OpeningHour extends Model
{
    /**
     * The attributes that are mass assignable.
     * @var list<string>
     */
    protected $fillable = [
        'venue_id',
        'day_of_week',
        'opens_at',
        'closes_at',
        'is_closed'
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'opens_at' => 'datetime:H:i',
        'closes_at' => 'datetime:H:i',
        'is_closed' => 'boolean',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'id', 
        'created_at', 
        'updated_at', 
        'venue_id'
    ];
}
