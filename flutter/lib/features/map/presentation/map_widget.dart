import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:tipsy/core/global_notice_notifier.dart';
import 'package:tipsy/features/map/data/map_notifier.dart';
import 'package:tipsy/features/map/presentation/area_count_pin.dart';
import 'package:tipsy/features/venue/presentation/venue_pin.dart';

/// Provider for position streem from [Geolocator]
/// used for updating device location on the map
final positionStreamProvider = StreamProvider<Position>((ref) {
  const settings = LocationSettings(
    accuracy: LocationAccuracy.bestForNavigation,
    distanceFilter: 0,
  );

  return Geolocator.getPositionStream(locationSettings: settings);
});

/// Map widget used in [MapScreen]
class MapWidget extends ConsumerStatefulWidget {
  const MapWidget({super.key});

  @override
  ConsumerState<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends ConsumerState<MapWidget>
    with TickerProviderStateMixin {
  // Animated controller handling camera on the map
  late final _animatedMapController = AnimatedMapController(vsync: this);
  Timer? _fetchTimer;

  /// Requests [mapStateNotifierProvider] for venues update
  Future<void> fetchMarkers() async {
    // Reference to `mapStateNotifier`
    final mapNotifier = ref.read(mapStateNotifierProvider.notifier);

    LatLngBounds bounds =
        _animatedMapController.mapController.camera.visibleBounds;
    double zoom = _animatedMapController.mapController.camera.zoom;

    // Request to fetch new venues in the bounds
    mapNotifier.fetchVenues(bounds, mapZoom: zoom);
  }

  /// Internal method called on map movement
  void _onPositionChange(MapCamera camera, bool hasGesture) {
    // New changes cancel older pending changes
    if (_fetchTimer?.isActive ?? false) {
      _fetchTimer!.cancel();
    }

    // Debounce preventing notifier spam
    // Changes has 300 ms delay before updating data
    _fetchTimer = Timer(const Duration(milliseconds: 300), () {
      // Checks if widget is still visible.
      if (!mounted) return;

      ref
          .read(mapStateNotifierProvider.notifier)
          .mapPositionChange(
            camera.center,
            mapZoom: camera.zoom,
            mapRotation: camera.rotation,
          );
      fetchMarkers();
    });
  }

  /// Moves camera center to provided [ll] and optionaly changes the zoom
  /// to new value provided in [zoom]
  void _cameraFocus(LatLng ll, {double? zoom}) {
    _animatedMapController.centerOnPoint(
      ll,
      zoom: zoom,
      curve: Curves.easeInOut,
      duration: Duration(milliseconds: 500),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current state of the map
    final mapState = ref.read(mapStateNotifierProvider);
    // Reference to `mapStateNotifierProvider`
    final mapNotifier = ref.read(mapStateNotifierProvider.notifier);

    // Handles new move requests from state
    ref.listen<LatLng?>(
      mapStateNotifierProvider.select((s) => s.mapMoveRequest),
      (_, LatLng? next) {
        if (next != null) {
          _cameraFocus(next, zoom: 18.5);
          mapNotifier.clearMapMoveRequest();
        }
      },
    );

    // Handles requests to center camera on device position
    ref.listen<bool>(mapStateNotifierProvider.select((s) => s.centerOnDevice), (
      _,
      next,
    ) async {
      // reacts only if values is set to true
      if (next == true) {
        mapNotifier.setCenterOnDevice(false);
        final state = ref.read(positionStreamProvider);

        state.when(
          // handling different state of device position
          data: (pos) {
            _cameraFocus(LatLng(pos.latitude, pos.longitude));
          },
          loading: () {},
          // is position is not available
          error: (err, stack) {
            ref.read(globalNoticeProvider.notifier).show("Pozice nenalezena.");
          },
        );
      }
    });

    return FlutterMap(
      mapController: _animatedMapController.mapController,
      options: MapOptions(
        onMapReady: fetchMarkers,
        // clicking on the map closes the keyboard
        onTap: (TapPosition tapPosition, LatLng point) {
          FocusScope.of(context).unfocus();
        },
        onPositionChanged: _onPositionChange,
        // Initial camera settings are set to the values from the state
        initialCenter: mapState.mapCenter,
        initialZoom: mapState.mapZoom,
        initialRotation: mapState.mapRotation,
      ),
      children: [
        TileLayer(
          // URL for map provider server
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: "com.tipsy.tipsy",
        ),

        Consumer(
          builder: (context, ref, child) {
            // Selected live values from the map notifier state.
            // Other changes dont cause rerender
            final venueList = ref.watch(
              mapStateNotifierProvider.select((s) => s.venueList),
            );
            final areaCountList = ref.watch(
              mapStateNotifierProvider.select((s) => s.areaCountList),
            );

            final positionAsync = ref.watch(positionStreamProvider);

            return MarkerLayer(
              markers: [
                // Device location marker
                positionAsync.when(
                  data: (pos) => Marker(
                    point: LatLng(pos.latitude, pos.longitude),
                    // Marker style
                    child: Stack(
                      children: [
                        ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Icon(
                            Icons.circle,
                            size: 30,
                            color: Colors.blue.shade500,
                          ),
                        ),
                        Icon(Icons.circle, size: 30, color: Colors.blue[700]),
                      ],
                    ),
                  ),
                  // Hide marker when device position data are not available
                  error: (err, stack) =>
                      const Marker(point: LatLng(0, 0), child: SizedBox()),
                  loading: () =>
                      const Marker(point: LatLng(0, 0), child: SizedBox()),
                ),

                // Area count pins
                ...areaCountList.map((e) {
                  return Marker(
                    rotate: true,
                    width: 80,
                    height: 80,
                    point: LatLng(e.lat, e.lng),
                    child: AreaCountPin(count: e.count),
                  );
                }),

                // Individual venue pins
                ...venueList.map((e) {
                  return Marker(
                    rotate: true,
                    width: 80,
                    height: 80,
                    point: LatLng(e.lat, e.lng),
                    child: GestureDetector(
                      onTap: () {
                        _cameraFocus(LatLng(e.lat, e.lng), zoom: 18.5);
                        FocusManager.instance.primaryFocus?.unfocus();
                        mapNotifier.showVenueCard(e);
                      },
                      child: VenuePin(venue: e),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ],
    );
  }
}
