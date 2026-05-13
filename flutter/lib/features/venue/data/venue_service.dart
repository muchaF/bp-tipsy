import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:tipsy/core/secure_storage_service.dart';
import 'package:tipsy/core/base_api_service.dart';


/// Provider for the [VenueService] instance.
final venueServiceProvider = Provider((ref) => VenueService());

/// Service for handling network requests related to venues.
class VenueService extends BaseApiService {
  /// Endpoints
  static const _venuePath = "api/venues/";
  static const _toggleFavouritePath = "api/venues/toggle_favourite";

  /// Fetches detailed informations about venue specified by its [id]
  Future<Map<String, dynamic>> getVenueById(int id) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.get(
      uriBuilder("$_venuePath$id"),
      headers: getHeaders(token)
    );

    return responseHandler(response);
  }

  /// Requests to change favourite status for venue specified by the [id]
  Future<Map<String, dynamic>> toggleFavourite(int id) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.post(
      uriBuilder(_toggleFavouritePath, queryParameters: {"venue_id" : "$id"}),
      headers: getHeaders(token),
      
    );

    return responseHandler(response);
  }
}