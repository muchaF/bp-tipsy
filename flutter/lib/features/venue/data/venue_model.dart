import 'package:tipsy/core/clock_service.dart';
import 'package:tipsy/features/offer/data/offer_model.dart';
import 'package:tipsy/features/venue/data/opening_hours_model.dart';

/// Model representing venue
class Venue {
  final int id;
  final String name;
  final String address;

  /// Opitonal venue description
  final String? description;
  final DateTime? lastModification;

  /// External resources
  final String? imageUrl;
  final String? webUrl;
  final String? phoneNumber;

  // Current offer
  final Offer? offer;

  /// Geographic location of the venue
  final double lat;
  final double lng;

  /// Map of openingHours
  final Map<int, OpeningHours> openingHoursMap;

  final OpeningHours? relevantOpeningHours;

  // if is liked by the user
  final bool isFavourite;

  /// Current open status
  /// `true` = open, `false` = closed, `null` = unknown
  final bool? isOpen;

  Venue({
    required this.id,
    required this.name,
    required this.address,
    this.description,
    required this.lastModification,
    this.imageUrl,
    this.webUrl,
    this.phoneNumber,
    this.offer,

    required this.lat,
    required this.lng,

    this.relevantOpeningHours,

    this.openingHoursMap = const {},
    required this.isFavourite,
    this.isOpen,
  });

  /// Checks if venue is open at a given time
  static (bool?, int) checkOpenStatus(
    DateTime datetime,
    OpeningHours? today,
    OpeningHours? yesterday,
  ) {
    int sinceMidnight = datetime.hour * 60 + datetime.minute;

    // 1. today opening hours are know
    // 2. today isnt closed
    // 3. it is already past today opening hour
    if (today != null &&
        today.isClosed == false &&
        today.openingHourMinutes()! <= sinceMidnight) {
      // venue is open even after midnight
      if (today.passMidnight() == true) {
        return (true, today.dayOfWeek);
      }
      // venue is not closed yet
      if (sinceMidnight < today.closingHourMinutes()!) {
        return (true, today.dayOfWeek);
      }
    }

    // 1. yesterday opening hours are known
    // 2. yesterday isnt closed
    // 3. yesterday is closing after midnight
    if (yesterday != null &&
        yesterday.isClosed == false &&
        yesterday.passMidnight()) {
      // venue is still open from yesterday (opening hours for yesterday was past midnight)
      if (sinceMidnight <= yesterday.closingHourMinutes()!) {
        return (true, yesterday.dayOfWeek);
      }
    }

    // if today opening hours are not known and venue is not open from yesterday, it is
    // not possible to decide if venue is closed or open
    if (today == null) {
      return (null, 0);
    }

    return (false, today.dayOfWeek);
  }

  /// Checks open status using current time from [ClockService]
  static (bool?, OpeningHours?) checkOpenStatusNow(
    Map<int, OpeningHours> openingHoursMap,
  ) {
    DateTime currentTime = ClockService().now;
    // helper varaibles for returning
    bool? isOpen;
    OpeningHours? relevantOpeningHours;

    int todayWeekday = currentTime.weekday;
    // handles end of the week
    int yesterdayWeekday = (todayWeekday > 1) ? todayWeekday - 1 : 7;
    int relevantWeekday = 0;

    (isOpen, relevantWeekday) = checkOpenStatus(
      currentTime,
      openingHoursMap[todayWeekday],
      openingHoursMap[yesterdayWeekday],
    );

    // if open status could be decided
    if (isOpen != null) {
      // by which week day it was decided
      relevantOpeningHours = openingHoursMap[relevantWeekday];
    }

    return (isOpen, relevantOpeningHours);
  }

  /// Creates instance of [Venue] from json API responses
  factory Venue.fromJson(Map<String, dynamic> json) {
    Map<int, OpeningHours> openingHoursMap = {
      for (var item in json["opening_hours"])
        item["day_of_week"]: OpeningHours.fromJson(item),
    };

    Offer? offer;
    int venueId = json["id"];
    String venueName = json["name"];

    // latest offer
    if ((json["offers"] as List).isNotEmpty) {
      offer = Offer.fromJson(venueId, venueName, json["offers"][0]);
    }

    // checks open status
    final (isOpen, relevantOpeningHours) = checkOpenStatusNow(openingHoursMap);

    final lastModification = json.containsKey("last_modification")
        ? DateTime.parse(json["last_modification"])
        : null;

    return Venue(
      id: venueId,
      name: venueName,
      address: json["address"],
      description: json["description"],

      imageUrl: json["image_url"],
      webUrl: json["web_url"],
      phoneNumber: json["phone_number"],
      lastModification: lastModification,

      offer: offer,

      lat: json["location"]['coordinates'][1],
      lng: json["location"]['coordinates'][0],

      relevantOpeningHours: relevantOpeningHours,

      openingHoursMap: openingHoursMap,
      isFavourite: json["is_favourite"],
      isOpen: isOpen,
    );
  }

  /// Returns a modified copy of this venue.
  Venue copyWith({bool? isFavourite, Offer? offer}) => Venue(
    id: id,
    name: name,
    address: address,
    description: description,
    imageUrl: imageUrl,
    lastModification: lastModification,
    phoneNumber: phoneNumber,
    webUrl: webUrl,
    offer: offer ?? this.offer,
    lat: lat,
    lng: lng,
    relevantOpeningHours: relevantOpeningHours,
    openingHoursMap: openingHoursMap,
    isFavourite: isFavourite ?? this.isFavourite,
    isOpen: isOpen,
  );
}
