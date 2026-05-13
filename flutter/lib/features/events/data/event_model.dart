class Event {
  final int eventId;
  final String name;
  final String description;
  final int? venueId;

  // Dates
  final DateTime publishAfter;
  final DateTime startsAt;
  final DateTime endsAt;

  // External resources
  final String? imageUrl;
  final String? webUrl;
  final String? phoneNumber;

  // Adress and location
  final double? lat;
  final double? lng;
  final String locationDescription;

  final bool isFavourite;
  final int favouriteCount;

  Event({
    required this.eventId,
    required this.name,
    required this.description,
    required this.publishAfter,
    required this.startsAt,
    required this.endsAt,
    this.venueId,
    this.lat,
    this.lng,
    this.imageUrl,
    this.webUrl,
    this.phoneNumber,
    required this.locationDescription,
    required this.isFavourite,
    required this.favouriteCount,
  });

/// Creates instance of [Event] from json API responses
factory Event.fromJson(Map<String, dynamic> json) {
    final locationData = json['location'];
    double? latitude;
    double? longitude;

    // if geographic location is in response
    if (locationData != null && locationData['coordinates'] != null) {
      List coords = locationData['coordinates'];
      if (coords.length >= 2) {
        longitude = coords[0]?.toDouble();
        latitude = coords[1]?.toDouble();
      }
    }

    return Event(
      eventId: json['id'],
      name: json['name'],
      description: json['description'],
      publishAfter: DateTime.parse(json['publish_after']),
      startsAt: DateTime.parse(json['starts_at']),
      endsAt: DateTime.parse(json['ends_at']),
      venueId: json['venue_id'],
      lat: latitude,
      lng: longitude,
      imageUrl: json["image_url"],
      webUrl: json["web_url"],
      phoneNumber: json["phone_number"],
      locationDescription: json['address'],
      isFavourite: json['is_favourite'],
      favouriteCount: json['favourite_count'],
    );
  }

  /// Returns a modified copy of this event.
  Event copyWith({bool? isFavourite, int? favouriteCount}) => Event(
    eventId : eventId,
    name : name,
    description : description,
    publishAfter : publishAfter,
    startsAt : startsAt,
    endsAt : endsAt,
    venueId : venueId,
    lat : lat,
    lng : lng,
    imageUrl: imageUrl,
    phoneNumber: phoneNumber,
    webUrl: webUrl,
    locationDescription : locationDescription,
    isFavourite : isFavourite ?? this.isFavourite,
    favouriteCount : favouriteCount ?? this.favouriteCount
  );
}
