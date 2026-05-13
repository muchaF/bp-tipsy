<?php

namespace Database\Seeders;

use App\Models\AreaCount;
use App\Models\Event;
use App\Models\Offer;
use App\Models\OpeningHour;
use App\Models\User;
use App\Models\Venue;
use Carbon\Carbon;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use MatanYadaev\EloquentSpatial\Objects\Point;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        /**
         * Venue 1
         */

        $venue1 = Venue::create([
            'image_url' => 'https://images.pexels.com/photos/5858062/pexels-photo-5858062.jpeg',
            'phone_number' => '582533055',
            'web_url' => 'https://www.drevenyvlk.cz/',
            'name' => 'U Božetěcha',
            'address' => 'Božetěchova 654, 612 00',
            'description' => "
Rodinný podnik s levným pivem a něčím na zub. Studenti a akademický personál vítáni! 

# Aktuální nabídka piv 
| Pivo | Typ | Stupně |\n| :--- | :--- | :--- |\n| Pilsner Urquell | Světlý ležák | 12° |\n| Radegast Ryze Hořká | Světlý ležák | 12° |\n| Volba sládků | Speciál (dle nabídky) | Variabilní |\n| Birell | Nealko | - |",
            'location' => new Point(49.2265436, 16.5971183, 4326),
        ]);

        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '1', 'opens_at' => '17:00:00', 'closes_at' => '02:00:00']);
        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '2', 'opens_at' => '17:00:00', 'closes_at' => '02:00:00']);
        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '3', 'opens_at' => '17:00:00', 'closes_at' => '02:00:00']);
        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '4', 'opens_at' => '17:00:00', 'closes_at' => '02:00:00']);
        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '5', 'opens_at' => '17:00:00', 'closes_at' => '02:00:00']);
        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '6', 'opens_at' => '13:00:00', 'closes_at' => '00:00:00']);
        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '7', 'is_closed' => true]);

        $offer1 = Offer::create([
            'venue_id' => $venue1->id,
            'name' => '2 + 1 PIVO ZDARMA!',
            'description' => 'Zákazníci, kteří koupí DVĚ libolovná piva, dostanou TŘETÍ ZDARMA na účet podniku',
            'valid_from' => Carbon::create(2026, 1, 1, 0, 0, 0),
            'valid_until' => Carbon::create(2027, 1, 1, 0, 0, 0),
        ]);

        /**
         * Venue 2
         */

        $venue2 = Venue::create([
            'name' => 'U Zlaté husy',
            'address' => 'Božetěchova 12, 612 00',
            'description' => 'Historický podnik s dlouholetou tradicí. Nezaručujeme zahlédnutí naší husy.',
            'location' => new Point(49.2262983, 16.5959783, 4326),
        ]);

        Offer::create([
            'venue_id' => $venue2->id,
            'name' => 'Propad',
            'description' => 'Propadnutý kupón',
            'valid_from' => Carbon::create(2025, 1, 1, 0, 0, 0),
            'valid_until' => Carbon::create(2026, 1, 1, 0, 0, 0),
        ]);

        /**
         * Venue 3
         */
        $venue3 = Venue::create([
            'image_url' => 'https://images.pexels.com/photos/8804894/pexels-photo-8804894.jpeg',
            'phone_number' => '111222333',
            'name' => 'Hospůdka na rohu',
            'address' => 'Metodějova 22, 612 00',
            'description' => "
Místo, kam se chodí na poctivě načepované pivo, dobré jídlo a hlavně na pohodu. U nás necháš starosti za dveřmi, sedneš s přáteli ke stolu a užíváš si atmosféru, která má svoje kouzlo. 

# Co u nás najdete
- Kulečník
- Šipky
- Dobré pivo, takže i náladu
",
            'location' => new Point(49.2286529, 16.5945948, 4326),
        ]);

        OpeningHour::create(['venue_id' => $venue3->id, 'day_of_week' => '1', 'opens_at' => '8:00:00', 'closes_at' => '20:00:00']);
        OpeningHour::create(['venue_id' => $venue3->id, 'day_of_week' => '2', 'opens_at' => '8:00:00', 'closes_at' => '20:00:00']);
        OpeningHour::create(['venue_id' => $venue3->id, 'day_of_week' => '3', 'opens_at' => '8:00:00', 'closes_at' => '20:00:00']);
        OpeningHour::create(['venue_id' => $venue3->id, 'day_of_week' => '4', 'opens_at' => '8:00:00', 'closes_at' => '20:00:00']);
        OpeningHour::create(['venue_id' => $venue3->id, 'day_of_week' => '5', 'opens_at' => '8:00:00', 'closes_at' => '20:00:00']);
        OpeningHour::create(['venue_id' => $venue3->id, 'day_of_week' => '6', 'opens_at' => '10:00:00', 'closes_at' => '22:00:00']);
        OpeningHour::create(['venue_id' => $venue3->id, 'day_of_week' => '7', 'opens_at' => '10:00:00', 'closes_at' => '22:00:00']);

        Offer::create([
            'venue_id' => $venue3->id,
            'name' => 'Tyčinky k pivu',
            'description' => 'Zakazníci s tímto kupónem dostanou k pivu tyčinky zdarma',
            'valid_from' => Carbon::create(2026, 1, 1, 0, 0, 0),
            'valid_until' => Carbon::create(2027, 1, 1, 0, 0, 0),
            'premium_only' => false
        ]);

        /**
         * Venue 4
         */

        $venue4 = Venue::create([
            'name' => 'U tajnůstkáře',
            'address' => 'Srbská 9, 612 00',
            'description' => 'Budete muset osobně přijít a zjistit, co tu máme. Snad se netrefíte mimo pracovní dobu.',
            'location' => new Point(49.2284962, 16.5864771, 4326),
        ]);

        /**
         * Venue 5
         */

        $venue5 = Venue::create([
            'name' => 'Fotbalový bar',
            'phone_number' => '452332222',
            'address' => 'Srbská 40, 621 00',
            'image_url' => 'https://images.pexels.com/photos/6241298/pexels-photo-6241298.jpeg',
            'description' => '
Máš rád pivo? Máš rád fotbal? Máš rád Brno? V tom případě musíš za námi.
',
            'location' => new Point(49.2272157, 16.5869357, 4326),
        ]);

        OpeningHour::create(['venue_id' => $venue5->id, 'day_of_week' => '1', 'opens_at' => '8:00:00', 'closes_at' => '23:00:00']);
        OpeningHour::create(['venue_id' => $venue5->id, 'day_of_week' => '2', 'opens_at' => '8:00:00', 'closes_at' => '23:00:00']);
        OpeningHour::create(['venue_id' => $venue5->id, 'day_of_week' => '3', 'opens_at' => '8:00:00', 'closes_at' => '23:00:00']);
        OpeningHour::create(['venue_id' => $venue5->id, 'day_of_week' => '4', 'opens_at' => '8:00:00', 'closes_at' => '23:00:00']);
        OpeningHour::create(['venue_id' => $venue5->id, 'day_of_week' => '5', 'opens_at' => '8:00:00', 'closes_at' => '23:00:00']);
        OpeningHour::create(['venue_id' => $venue5->id, 'day_of_week' => '6', 'opens_at' => '10:00:00', 'closes_at' => '22:00:00']);
        OpeningHour::create(['venue_id' => $venue5->id, 'day_of_week' => '7', 'opens_at' => '10:00:00', 'closes_at' => '22:00:00']);

        Offer::create([
            'venue_id' => $venue5->id,
            'name' => '1 PIVO ZDARMA',
            'description' => 'Jedno pivo zdarma pro zákazníky co se dostaví v libovolném sportnovím dresu.',
            'valid_from' => Carbon::create(2026, 1, 1, 0, 0, 0),
            'valid_until' => Carbon::create(2027, 1, 1, 0, 0, 0),
            'premium_only' => false
        ]);

        /**
         * Venue 6
         */
                $venue6 = Venue::create([
            'name' => 'Na Slovaňáku',
            'web_url' => 'https://cs.wikipedia.org/wiki/Slovansk%C3%A9_n%C3%A1m%C4%9Bst%C3%AD_(Brno)',
            'address' => 'Slovanské náměstí 31, 621 00',
            'image_url' => 'https://images.pexels.com/photos/18999214/pexels-photo-18999214.jpeg',
            'description' => "
Klidný podnik ve stínu stromů, kde si dopřejete pohodu jako nikde jinde.

# Stálá nabídka lihovin 
| Název | Cena |\n| :--- | :--- |\n| Rum | 40 Kč/4cl |\n| Whiskey | 60 Kč/4cl |\n| Brandey | 65 Kč/4cl |",
            'location' => new Point(49.2231202, 16.5911790, 4326),
        ]);

        OpeningHour::create(['venue_id' => $venue6->id, 'day_of_week' => '1', 'opens_at' => '8:00:00', 'closes_at' => '18:00:00']);
        OpeningHour::create(['venue_id' => $venue6->id, 'day_of_week' => '2', 'opens_at' => '8:00:00', 'closes_at' => '18:00:00']);
        OpeningHour::create(['venue_id' => $venue6->id, 'day_of_week' => '3', 'opens_at' => '8:00:00', 'closes_at' => '18:00:00']);
        OpeningHour::create(['venue_id' => $venue6->id, 'day_of_week' => '4', 'opens_at' => '8:00:00', 'closes_at' => '18:00:00']);
        OpeningHour::create(['venue_id' => $venue6->id, 'day_of_week' => '5', 'opens_at' => '8:00:00', 'closes_at' => '18:00:00']);
        OpeningHour::create(['venue_id' => $venue6->id, 'day_of_week' => '6', 'opens_at' => '10:00:00', 'closes_at' => '16:00:00']);
        OpeningHour::create(['venue_id' => $venue1->id, 'day_of_week' => '7', 'is_closed' => true]);

        Offer::create([
            'venue_id' => $venue6->id,
            'name' => '1 + 1 ZDARMA',
            'description' => 'Vyber si dvě lihoviny ze stálé nabídky a levnější z nich bude zcela zdarma.',
            'valid_from' => Carbon::create(2026, 1, 1, 0, 0, 0),
            'valid_until' => Carbon::create(2027, 1, 1, 0, 0, 0),
        ]);

        /**
         * Event 1
         */


        Event::create([
            'name' => 'Pivní maraton po Řečkovicích',
            'image_url' => 'https://images.pexels.com/photos/36732202/pexels-photo-36732202.jpeg',
            'description' => "
Připrav se na pořádkou výzvu! Čeká tě obchůzka všech výčepů v Řečkovících, kde tě už budou čekat s oroseným pivem. Na celkové trase je 8 podniků, kde jeden je lepší než druhý, tak si udělej čas a pojď s námi!
# Co si vzít sebou
- Sice z hospody do hospody, ale stále budeme chodit, takže určitě pohodlné boty.
- Pořádně se najez, ať dojdeš do cíle.
- Úsměv na tváři :-)
",
            'phone_number' => '552033123',
            
'publish_after' => now(),
            'starts_at' => now()->addDays(56)->setHour(18)->setMinute(0),
            'ends_at' => now()->addDays(57)->setHour(18)->setMinute(0),
            'venue_id' => null,
            'location' => new Point(49.2622983, 16.5989783, 4326),
            'location_description' => 'Konečná šaliny 1 v Řečkovicích',
        ]);

        /**
         * Event 2
         */

        Event::create([
            'name' => 'Hospodský kvíz',
            'description' => 'Máte soutěživou duši?
Nestačí vám vědomostní otázky ve škole nebo v práci? Přijďte otestovat své znalosti v našem pravidelném Hospodském kvízu! Čeká vás 5 tematických kol, celkem 55 otázek a skvělá atmosféra.

# O co hrajeme?
Kromě titulu nejchytřejšího týmu večera se můžete těšit na:
* Poukaz na konzumaci u nás v hodnotě **500 Kč**
* Láhev výběrového alkoholu pro vítěze
* Slevu na příští startovné

# Jak se přihlásit?
Týmy mohou mít 2 až 8 členů. Registrace probíhá přímo u obsluhy nebo telefonicky. Doporučujeme se dostavit alespoň 15 minut předem, abyste si stihli objednat pivo a připravit se na první kolo!',
            'image_url' => 'https://thebigfatquiz.com/wp-content/uploads/2021/06/Quiz_Night-41-1024x602.jpeg',
            'phone_number' => '552033123',
            'publish_after' => now(),
            'starts_at' => now()->addDays(50)->setHour(18)->setMinute(0),
            'ends_at' => now()->addDays(53)->setHour(18)->setMinute(0),
            'venue_id' => $venue1->id,
            'location' => null,
            'location_description' => null,
        ]);

        AreaCount::create([
            'zoom_level' => 15,
            'location' => new Point(49.2271649, 16.5958971, 4326),
            'count' => 3,
        ]);

        AreaCount::create([
            'zoom_level' => 15,
            'location' => new Point(49.2278560, 16.5867064, 4326),
            'count' => 2,
        ]);

        AreaCount::create([
            'zoom_level' => 15,
            'location' => new Point(49.2231202, 16.5911790, 4326),
            'count' => 1,
        ]);
    }
}
