# Tipsy
Repozitář pro bakalářskou práci: Mobilní aplikace pro přehled a inzerci lokálních podniků

## Release 
Release aplikace je dostupný přes odkaz:
https://github.com/muchaF/bp-tipsy


## Obsah repozitáře
### Zdrojové kody pro Flutter
```
flutter/
└── lib/
    ├── core/       - sdílená logika
    ├── features/   - hlavní funkce aplikace
    ├── theme/      - vzhled aplikace
    ├── widgets/    - znovupoužitelné widgety
    ├── app.dart    - kořenový widget
    └── main.dart   - vstupní bod aplikace
```
### Zdrojové kody pro Laravel
```
laravel/
├── app/
│   ├── Http/            
│   │   └── Controllers/  - controllery pro zpracování požadavků
│   └── Models/           - modely reprezentující tabulky databáze
├── database/
│   ├── migrations/       - skripty pro úpravu databáze
│   └── seeders/          - naplnění databáze testovacími daty
└── routes/
    └── api.php           - definuje API endpointy a napojuje na controllery
```

## Jak spustit Laravel
Pro spuštění je použit CLI nástroj Laravel Sail pro práci s výchozím Docker prostředím pro Laravel. 

### Požadavky:
- Docker
- Docker compose

### Kroky:
1. Stažení knihoven (složka `vendor/`) přes bez PHP přes docker
```
docker run --rm \ 
    -u "$(id -u):$(id -g)" \
    -v "$(pwd):/var/www/html" \
    -w /var/www/html \
    laravelsail/php83-composer:latest \
    composer install --ignore-platform-reqs
```
2. Spuštění přes Laravel Sail
```
./vendor/bin/sail up 
```
3. Migrování databáze a inicializace testovacích dat
```
./vendor/bin/sail artisan migrate:fresh --seed
```

## Jak spustit Flutter 
Překlad vyžaduje stažení vývojářského prostředí pro Flutter, popsaného v oficiální dokumentaci: https://docs.flutter.dev/install/quick