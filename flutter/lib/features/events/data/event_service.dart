import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:http/http.dart' as http;
import 'dart:async';

import 'package:tipsy/core/secure_storage_service.dart';
import 'package:tipsy/core/base_api_service.dart';

/// Provider for the [EventService] instance
final eventServiceProvider = Provider((ref) => EventService());


/// Service for handling network requests related to events.
class EventService extends BaseApiService {
  // Endpoints
  static const _index = "api/events";
  static const _toggleFavourite = "api/events/toggle_favourite";

  /// Fetches events
  Future<Map<String, dynamic>> getEvents() async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.get(
      uriBuilder(_index),
      headers: getHeaders(token),
    );

    return responseHandler(response);
  }

  /// Requests to change favourite status for event specified by the [id]
  Future<Map<String, dynamic>> toggleFavourite(int id) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.post(
      uriBuilder(_toggleFavourite, queryParameters: {"event_id" : "$id"}),
      headers: getHeaders(token),
    );

    return responseHandler(response);
  }
}