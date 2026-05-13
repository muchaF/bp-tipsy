/// Model representing offer.
class Offer {
  final int offerId;
  final String name;
  final String description;

  // Timestamps
  final DateTime validFrom;
  final DateTime validUntil;
  final DateTime? usedAt;

  // Informations for usability
  final bool usable;
  final bool premiumOnly;

  // Venue informations
  final int venueId;
  final String venueName;

  Offer({
    required this.offerId,
    required this.name,
    required this.description,
    required this.validFrom,
    required this.validUntil,
    required this.usedAt,
    required this.usable,
    required this.venueId,
    required this.venueName,
    required this.premiumOnly,
  });

  /// Creates instance of [Offer] from json API responses
  factory Offer.fromJson(
    int venueId,
    String venueName,
    Map<String, dynamic> json,
  ) {
    return Offer(
      offerId: json["id"],
      name: json["name"],
      description: json["description"],
      validFrom: DateTime.parse(json["valid_from"]),
      validUntil: DateTime.parse(json["valid_until"]),
      usedAt: DateTime.tryParse(json["used_at"]?? ""),
      usable: json["is_usable"],
      premiumOnly: json["premium_only"],

      venueId: venueId,
      venueName: venueName,
    );
  }

  /// Creates instance of [Offer] with placeholder data
  factory Offer.placeholder() {
    return Offer(
      offerId: 0,
      name: "null",
      description: "null",
      validFrom: DateTime.now(),
      validUntil: DateTime.now(),
      usedAt: null,
      usable: false,
      venueId: 0,
      venueName: "null",
      premiumOnly: false
    );
  }

  /// Returns a modified copy of this offer.
  Offer copyWith({DateTime? usedAt}) => Offer(
    offerId: offerId,
    name: name,
    description: description,
    validFrom: validFrom,
    validUntil: validUntil,
    usedAt: usedAt ?? this.usedAt,
    usable: usable,
    premiumOnly: premiumOnly,
    venueId: venueId,
    venueName: venueName,
  );
}
