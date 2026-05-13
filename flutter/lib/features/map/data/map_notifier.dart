import 'package:flutter/cupertino.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:tipsy/core/clock_service.dart';
import 'package:tipsy/features/map/data/map_service.dart';
import 'package:tipsy/features/venue/data/venue_model.dart';
import 'package:tipsy/features/venue/data/venue_service.dart';

/// Model for count of venues in area
class AreaCount {
  final double lat;
  final double lng;
  final int count;

  AreaCount({required this.lat, required this.lng, required this.count});

  /// Creates instance of [AreaCount] from json API response
  factory AreaCount.fromJson(Map<String, dynamic> json) {
    return AreaCount(
      lat: json["location"]['coordinates'][1],
      lng: json["location"]['coordinates'][0],
      count: json["count"],
    );
  }
}

/// State for [MapStateNotifier]
class MapState {
  // Camera values
  final LatLng mapCenter;
  final double mapZoom;
  final double mapRotation;

  // Visibility of [VenuePreview]
  final bool venuePreview;
  final Venue? focusedVenue;

  // Map markers data
  final List<Venue> venueList;
  final List<AreaCount> areaCountList;

  // Bounds and zoom used in last fetch
  final LatLngBounds? fetchedBounds;
  final double? fetchedZoom;

  // Map requests
  final LatLng? mapMoveRequest;
  final bool centerOnDevice;

  MapState({
    required this.mapCenter,
    required this.mapZoom,
    this.mapRotation = 0,
    this.venuePreview = false,
    this.centerOnDevice = false,
    this.areaCountList = const [],
    this.venueList = const [],
    this.focusedVenue,
    this.mapMoveRequest,
    this.fetchedBounds,
    this.fetchedZoom,
  });

  /// Returns a modified copy of this state.
  MapState copyWith({
    LatLng? mapCenter,
    double? mapZoom,
    double? mapRotation,
    bool? venuePreview,
    List<Venue>? venueList,
    List<AreaCount>? areaCountList,
    Venue? focusedVenue,
    LatLng? mapMoveRequest,
    LatLngBounds? fetchedBounds,
    double? fetchedZoom,
    bool? centerOnDevice,
  }) => MapState(
    mapCenter: mapCenter ?? this.mapCenter,
    mapZoom: mapZoom ?? this.mapZoom,
    mapRotation: mapRotation ?? this.mapRotation,
    venuePreview: venuePreview ?? this.venuePreview,
    focusedVenue: focusedVenue ?? this.focusedVenue,
    venueList: venueList ?? this.venueList,
    mapMoveRequest: mapMoveRequest ?? this.mapMoveRequest,
    fetchedBounds: fetchedBounds ?? this.fetchedBounds,
    areaCountList: areaCountList ?? this.areaCountList,
    fetchedZoom: fetchedZoom ?? this.fetchedZoom,
    centerOnDevice: centerOnDevice ?? this.centerOnDevice,
  );
}

/// Provider for the [MapStateNotifier] instance
final mapStateNotifierProvider = NotifierProvider<MapStateNotifier, MapState>(
  MapStateNotifier.new,
);

/// State notifier that manages state of map screen
class MapStateNotifier extends Notifier<MapState> {
  @override
  MapState build() {
    checkAndRequestPermission();

    /// Initial map position
    return MapState(mapCenter: LatLng(49.2265436, 16.5971183), mapZoom: 16);
  }

  /// Requests permission from user to use device location
  Future<bool> checkAndRequestPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Modified code snippet from geolocator plugin website:
    // https://pub.dev/packages/geolocator
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    // Checks if service is enabled
    if (!serviceEnabled) {
      return false;
    }
    // Checks permisions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }

  /// Set requests to center map on device
  void setCenterOnDevice(bool value) {
    state = state.copyWith(centerOnDevice: value);
  }

  /// Set requests to center map on [newMapCenter]
  void mapPositionChange(
    LatLng newMapCenter, {
    double? mapZoom,
    double? mapRotation,
  }) {
    state = state.copyWith(
      mapCenter: newMapCenter,
      mapZoom: mapZoom,
      mapRotation: mapRotation,
    );
  }

  /// Handles location search based on [query]
  Future<void> searchAction(String query) async {
    List<(String, LatLng)> result = await ref
        .read(mapServiceProvider)
        .nominationFetch(query, 1);
    // If exists result for requestes query
    if (result.isEmpty == false) {
      hideVenueCard();
      setMapMoveRequest(result[0].$2);
    }
  }

  /// Extends [mapBounds] on each side by [paddingFactor]
  LatLngBounds _getExpandedBounds(
    LatLngBounds mapBounds, {
    double paddingFactor = 0.25,
  }) {
    final latDiff = mapBounds.north - mapBounds.south;
    final lngDiff = mapBounds.east - mapBounds.west;

    return LatLngBounds(
      LatLng(
        mapBounds.south - (latDiff * paddingFactor),
        mapBounds.west - (lngDiff * paddingFactor),
      ),
      LatLng(
        mapBounds.north + (latDiff * paddingFactor),
        mapBounds.east + (lngDiff * paddingFactor),
      ),
    );
  }

  /// Checks if [visibleBounds] are in the [fetchedBounds]
  bool _visibleInFetched(
    LatLngBounds visibleBounds,
    LatLngBounds fetchedBounds,
  ) {
    return (visibleBounds.north <= fetchedBounds.north &&
        visibleBounds.south >= fetchedBounds.south &&
        visibleBounds.east <= fetchedBounds.east &&
        visibleBounds.west >= fetchedBounds.west);
  }

  /// Fetches venues in area within provided [bounds] or count of
  /// venues in area, based on [mapZoom].
  ///
  /// If called with [forceFetch] set to true, refetches of loaded area are enabled
  Future<void> fetchVenues(
    LatLngBounds bounds, {
    bool forceFetch = false,
    required double mapZoom,
  }) async {
    // Threshhold for fetching count of venue in area
    const mapZoomTreshold = 15;

    if (forceFetch) {
      _fetchFocusedVenue();
    }

    // Check if fetch should be skipped
    if (forceFetch == false &&
        // something was already fetched
        (state.fetchedZoom != null && state.fetchedBounds != null) &&
        // zoom level treshhold hasnt changed
        (mapZoom < mapZoomTreshold) == (state.fetchedZoom! < mapZoomTreshold) &&
        // visible area is in already fetched area
        _visibleInFetched(bounds, state.fetchedBounds!)) {
      return;
    }

    // Extends bounds for new fetch
    bounds = _getExpandedBounds(bounds);

    // Individual venue fetch
    if (mapZoom > 15) {
      try {
        Map<String, dynamic> result = await ref
            .read(mapServiceProvider)
            .fetchVenues(bounds);
        // Updates local time offset using fetched server time
        DateTime parsedDatetime = DateTime.parse(result["server_time"]);
        ClockService().updateOffset(parsedDatetime);
        state = state.copyWith(
          venueList: (result["venues"] as List)
              .map((e) => Venue.fromJson(e))
              .toList(),
          areaCountList: [],
          fetchedBounds: bounds,
          fetchedZoom: mapZoom,
        );
      } catch (e) {
        debugPrint(e.toString());
      }
      // Count of venue in area fetch
    } else {
      try {
        Map<String, dynamic> result = await ref
            .read(mapServiceProvider)
            .fetchAreaCount(bounds, 15);
        state = state.copyWith(
          areaCountList: (result["area_counts"] as List)
              .map((e) => AreaCount.fromJson(e))
              .toList(),
          venueList: [],
          fetchedBounds: bounds,
          fetchedZoom: mapZoom,
        );
      } catch (e) {
        debugPrint(e.toString());
      }
    }
  }

  // Forces refetch of venues
  void refetchVenues() {
    if (state.fetchedBounds != null) {
      fetchVenues(
        state.fetchedBounds!,
        forceFetch: true,
        mapZoom: state.mapZoom,
      );
    }
  }

  /// Updates venue data used in [VenuePreview]
  Future<void> _fetchFocusedVenue() async {
    // skip if no venue is selected or not in preview
    if (state.focusedVenue == null || state.venuePreview == false) {
      return;
    }

    try {
      Map<String, dynamic> result = await ref
          .read(venueServiceProvider)
          .getVenueById(state.focusedVenue!.id);
      Venue venue = Venue.fromJson(result["venue"]);
      showVenueCard(venue);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  /// Opens [VenuePreview] for provided [venue]
  void showVenueCard(Venue venue) {
    state = state.copyWith(venuePreview: true, focusedVenue: venue);
  }

  /// Closes [VenuePreview]
  void hideVenueCard() {
    state = state.copyWith(venuePreview: false);
  }

  /// Set new request to center map on provided [newMapCenter]
  void setMapMoveRequest(LatLng newMapCenter) {
    state = state.copyWith(mapMoveRequest: newMapCenter);
  }

  /// Method for clearing map move request
  void clearMapMoveRequest() {
    /// .copyWith could not be used because null values are ignored
    state = MapState(
      mapCenter: state.mapCenter,
      mapZoom: state.mapZoom,
      mapRotation: state.mapRotation,
      venuePreview: state.venuePreview,
      focusedVenue: state.focusedVenue,
      venueList: state.venueList,
      mapMoveRequest: null,
      fetchedBounds: state.fetchedBounds,
      areaCountList: state.areaCountList,
    );
  }
}
