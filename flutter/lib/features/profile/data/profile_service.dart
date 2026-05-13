import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:tipsy/core/base_api_service.dart';
import 'dart:async';
import 'package:tipsy/core/secure_storage_service.dart';

/// Provider for the [ProfileService] instance.
final profileServiceProvider = Provider((ref) => ProfileService());

/// Service for handling network requests related to user profile managment.
class ProfileService extends BaseApiService {
  /// Endpoints
  static const _loginPath = "api/login";
  static const _registationPath = "api/registration";
  static const _statusPath = "api/auth/status";
  static const _passwordResetPath = "api/reset_password";
  static const _favouriteVenuesPath = "api/user/favourite_venues";
  static const _premiumPaymentValidationPath = "api/payment/validate";
  static const _changeEmailPath = "api/user/change_email";
  static const _changePasswordPath = "api/user/change_password";

  /// Fetches detailed informations about user using [token]
  Future<Map<String, dynamic>> getUser() async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.get(
      uriBuilder(_statusPath),
      headers: getHeaders(token),
    );
    return responseHandler(response);
  }

  /// Requests to login with [email] and [password]
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      uriBuilder(_loginPath),
      headers: getHeaders(),
      body: jsonEncode({
        "email": email,
        "password": password,
        "device_name": "phone",
      }),
    );

    return responseHandler(response);
  }

  /// Requests registration of new account with [email] and [password]
  Future<Map<String, dynamic>> registration(
    String email,
    String password,
  ) async {
    final response = await http.post(
      uriBuilder(_registationPath),
      headers: getHeaders(),
      body: jsonEncode({
        "email": email,
        "password": password,
        "device_name": "phone",
      }),
    );
    return responseHandler(response);
  }

  /// Requests password reset of account registered under [email]
  Future<Map<String, dynamic>> resetPassword(String email) async {
    final response = await http.post(
      uriBuilder(_passwordResetPath),
      headers: getHeaders(),
      body: jsonEncode({"email": email}),
    );
    return responseHandler(response);
  }

  /// Fetch list of users favourite venues
  Future<Map<String, dynamic>> getFavouriteVenues() async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.get(
      uriBuilder(_favouriteVenuesPath),
      headers: getHeaders(token),
    );

    return responseHandler(response);
  }

  /// Requests account upgrade to premium using the [paymentResult]
  Future<Map<String, dynamic>> premiumPayment(dynamic paymentResult) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.post(
      uriBuilder(_premiumPaymentValidationPath),
      headers: getHeaders(token),
      body: jsonEncode({"payment_result": paymentResult}),
    );

    return responseHandler(response);
  }

  /// Requests change from old email to provided [email]
  /// using the [password]
  Future<Map<String, dynamic>> changeEmail(
    String email,
    String password,
  ) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.post(
      uriBuilder(_changeEmailPath),
      headers: getHeaders(token),
      body: jsonEncode({"email": email, "password": password}),
    );

    return responseHandler(response);
  }

  /// Requests change from old password to provided [newPassword]
  /// using the [password]
  Future<Map<String, dynamic>> changePassword(
    String newPassword,
    String password,
  ) async {
    final String? token = await SecureStorageService.getToken();

    final response = await http.post(
      uriBuilder(_changePasswordPath),
      headers: getHeaders(token),
      body: jsonEncode({"new_password": newPassword, "password": password}),
    );

    return responseHandler(response);
  }
}
