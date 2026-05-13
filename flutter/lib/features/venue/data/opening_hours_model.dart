/// Model representing opening hours for single weekday
class OpeningHours {
  /// Weekday number (1 = Monday, 7 = Sunday)
  final int dayOfWeek;

  /// Opening hours in HH:mm format
  final String? openingHour;
  final String? closingHour;

  /// Whether the venue is closed on this weekday.
  final bool isClosed;

  /// Converts HH:mm string to number of minutes
  int? _daytimeToMinutes(String? daytime) {
    if (daytime == null) {
      return null;
    }

    List<String> parts = daytime.split(":");
    if (parts.length != 2) {
      return null;
    }

    int? hours = int.tryParse(parts[0]);
    int? minutes = int.tryParse(parts[1]);
    if (hours == null || minutes == null) {
      return null;
    }

    return (hours * 60) + minutes;
  }

  /// Returns [openingHour] in minutes
  int? openingHourMinutes() {
    return _daytimeToMinutes(openingHour);
  }

  /// Returns [closeingHour] in minutes
  int? closingHourMinutes() {
    return _daytimeToMinutes(closingHour);
  }

  /// Returns true if [closingHour] is the next day 
  bool passMidnight() {
    int? opening = openingHourMinutes();
    int? closing = closingHourMinutes();
    if (closing == null || opening == null ) {
      return false;
    }
    return closing < opening;
  }

  OpeningHours({
    required this.dayOfWeek,
    this.openingHour,
    this.closingHour,
    required this.isClosed,
  });

  /// Creates instance of [OpeningHours] from json API responses
  factory OpeningHours.fromJson(Map<String, dynamic> json) {
    return OpeningHours(
      dayOfWeek: json['day_of_week'],
      openingHour: json['opens_at'],
      closingHour: json['closes_at'],
      isClosed: json['is_closed'],
    );
  }
}