/// Singleton service that provides approximation of server time
class ClockService {
  // Offset between local and server time which is initiality set to 0
  Duration _offset = Duration();

  static final ClockService _instance = ClockService._internal();

  factory ClockService() {
    return _instance;
  }

  ClockService._internal();

  // Returns approximation of server time
  DateTime get now {
    return DateTime.now().add(_offset);
  }

  /// Updates offset by calculating difference between local time 
  /// and provided [referenceTime]
  void updateOffset(DateTime referenceTime) {
    _offset = referenceTime.difference(DateTime.now());
  }
}