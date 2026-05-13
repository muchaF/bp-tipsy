import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:tipsy/core/secure_storage_service.dart';
import 'package:tipsy/core/base_api_service.dart';

/// Provider for the [OfferService] instance.
final offerServiceProvider = Provider((ref) => OfferService());

/// Service for handling network requests related to venues.
class OfferService extends BaseApiService {
  /// Endpoints
  static const _useOfferPath = "api/offer/use";

  /// Requests activation of the offer specified by provided [id]
  Future<Map<String, dynamic>> useOffer(int id) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.post(
      uriBuilder(_useOfferPath, queryParameters: {"offer_id": "$id"}),
      headers: getHeaders(token),
    );

    return responseHandler(response);
  }
}
