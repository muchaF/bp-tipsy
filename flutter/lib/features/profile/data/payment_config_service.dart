import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:tipsy/core/base_api_service.dart';
import 'package:tipsy/core/secure_storage_service.dart';

/// Provider for the [PaymentConfigService] instance
final paymentConfigServiceProvider = Provider((ref) => PaymentConfigService());

/// Service for handling network requests related to payment configuration.
class PaymentConfigService extends BaseApiService {
  // Endpoints
  static const _paymentConfigPath = "api/payment/config";

  // Requests payment config from the server
  Future<Map<String, dynamic>> getConfig() async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.get(
      uriBuilder(_paymentConfigPath),
      headers: getHeaders(token),
    );

    return responseHandler(response);
  }
}
