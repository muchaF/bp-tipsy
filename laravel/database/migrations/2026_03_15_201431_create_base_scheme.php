<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {

        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            
            $table->dateTime('received_at');
            $table->decimal('amount',8, 2);
            $table->string('currency', 3);
            $table->boolean('canceled')->default(false); 

            $table->json('payment_data')->nullable();
            $table->string('transaction_id')->unique();
            
            $table->timestamps();
        });

        Schema::create('venues', function (Blueprint $table) {
            $table->id();
            $table->timestamps();
            
            $table->string("image_url")->nullable();
            $table->string("web_url")->nullable();
            $table->string("phone_number")->nullable();
            $table->dateTime('last_modification')->useCurrent();;
            $table->string("name");
            $table->string("address");
            $table->geography("location", subtype: 'point', srid: 4326);
            $table->spatialIndex("location");
            $table->text("description")->nullable();
        });

        Schema::create('area_counts', function (Blueprint $table) {
            $table->id();
            $table->timestamps();
            $table->unsignedTinyInteger('zoom_level');
            $table->geography("location", subtype: 'point', srid: 4326);
            $table->spatialIndex("location");
            $table->integer("count");
        });

        Schema::create('opening_hours', function (Blueprint $table) {
            $table->id();
            $table->timestamps();
            
            $table->foreignId("venue_id")->constrained()->cascadeOnDelete();
            
            $table->unsignedTinyInteger("day_of_week");

            $table->time('opens_at')->nullable(); 
            $table->time('closes_at')->nullable();
            
            $table->boolean('is_closed')->default(false);
        });

        Schema::create('offers', function (Blueprint $table) {
            $table->id();
            $table->timestamps();

            $table->foreignId("venue_id")->constrained()->cascadeOnDelete();
            $table->text("name");
            $table->text("description");
            $table->boolean("premium_only")->default(true);
            $table->dateTime("valid_from");
            $table->dateTime("valid_until");
        });

        Schema::create('used_offers', function (Blueprint $table) {
            $table->id();
            $table->timestamps();

            $table->foreignId('offer_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->dateTime("used_at");
        }); 

        Schema::create('favourite_venues', function (Blueprint $table) {
            $table->id();
            $table->timestamps();

            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('venue_id')->constrained()->cascadeOnDelete();
            $table->unique(['user_id', 'venue_id']);
        });

        Schema::create('events', function (Blueprint $table) {
            $table->id();
            $table->timestamps();

            $table->string("name");
            $table->text("description");
            $table->dateTime("publish_after")->index();
            $table->dateTime("starts_at");
            $table->dateTime("ends_at");

            $table->string("image_url")->nullable();
            $table->string("web_url")->nullable();
            $table->string("phone_number")->nullable();

            $table->foreignId('venue_id')->nullable()->constrained()->onDelete('set null');

            $table->geography("location", subtype: 'point', srid: 4326)->nullable();
            $table->string("location_description")->nullable();
        });

        Schema::create('favourite_events', function (Blueprint $table) {
            $table->id();
            $table->timestamps();

            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('event_id')->constrained()->cascadeOnDelete();
            $table->unique(['user_id', 'event_id']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('subscriptions');
        Schema::dropIfExists('opening_hours');
        Schema::dropIfExists('favourite_venues');
        Schema::dropIfExists('venues');
        Schema::dropIfExists('area_counts');
        Schema::dropIfExists('used_offers');
        Schema::dropIfExists('offers');
        Schema::dropIfExists('favourite_events');
        Schema::dropIfExists('events');
    }
};
