import "package:flutter/material.dart";
import "package:flutter_map/flutter_map.dart";
import "package:latlong2/latlong.dart";
import "package:tipsy/core/base_api_service.dart";
import "package:tipsy/core/secure_storage_service.dart";
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for the [MapService] instance
final mapServiceProvider = Provider((ref) => MapService());

/// Service for handling network requests related to map.
class MapService extends BaseApiService {
  // Endpoints
  static const _venueMapPath = "/api/venues/in_area";
  static const _venueMapCountPath = "/api/venues/in_area_count";

  /// Fetches venues in the area within the provided [bounds]
  Future<Map<String, dynamic>> fetchVenues(LatLngBounds bounds) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.get(
      uriBuilder(
        _venueMapPath,
        queryParameters: {
          "north": bounds.north.toString(),
          "east": bounds.east.toString(),
          "west": bounds.west.toString(),
          "south": bounds.south.toString(),
        },
      ),
      headers: getHeaders(token),
    );

    return responseHandler(response);
  }

  /// Fetches counts of venues in areas based on [zoomLevel] and visible [bounds]
  Future<Map<String, dynamic>> fetchAreaCount(
    LatLngBounds bounds,
    int zoomLevel,
  ) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.get(
      uriBuilder(
        _venueMapCountPath,
        queryParameters: {
          "north": bounds.north.toString(),
          "east": bounds.east.toString(),
          "west": bounds.west.toString(),
          "south": bounds.south.toString(),
          "zoom_level": zoomLevel.toString(),
        },
      ),
      headers: getHeaders(token),
    );
    return responseHandler(response);
  }

  /// Requests suggestions for [search]
  Future<List<(String, LatLng)>> nominationFetch(
    String search,
    int limit,
  ) async {
    // url encode query
    search = search.replaceAll("+", " ");
    // suggestions server address (OpenStreetMap) with query parameters
    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/search?q=$search&format=json&limit=$limit",
    );

    try {
      final response = await http.get(
        url,
        headers: {"User-Agent": "Tipsy/dev"},
      );

      final List<dynamic> data = responseHandler(response);

      return List<(String, LatLng)>.from(
        data.map((e) {
          double lat = double.parse(e['lat']);
          double lon = double.parse(e['lon']);
          String displayName = e["display_name"];

          return (displayName, LatLng(lat, lon));
        }),
      );
    } catch (e) {
      debugPrint(e.toString());
      return [];
    }
  }
}
